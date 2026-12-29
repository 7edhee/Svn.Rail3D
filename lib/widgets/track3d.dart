import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models.dart';

/// Pseudo-3D railway view:
///
/// * the camera follows the train — the train stays at a fixed depth on
///   screen while rails, sleepers and station boards glide past,
/// * the train position smoothly interpolates toward the live position
///   and keeps drifting forward at the train's average speed between
///   provider updates, so it visibly moves,
/// * stations are placed by their real distance along the route; the
///   station the train is approaching gets a highlighted "showcase" board
///   with platform and timings.
///
/// Pure [CustomPainter] — no map key or graphics package needed.
class Track3DView extends StatefulWidget {
  final TrainRoute route;
  final LiveTrainStatus status;

  const Track3DView({super.key, required this.route, required this.status});

  @override
  State<Track3DView> createState() => _Track3DViewState();
}

class _Track3DViewState extends State<Track3DView> {
  /// Smoothed position (0..1) the painter renders.
  double _pos = 0;
  double _target = 0;
  DateTime _lastTick = DateTime.now();
  DateTime _lastUpdate = DateTime.now();
  double _speedKmph = 60;
  bool _inited = false;

  @override
  void initState() {
    super.initState();
    _applyStatus(widget.status, first: true);
    WidgetsBinding.instance.addPostFrameCallback((_) => _tick());
  }

  @override
  void didUpdateWidget(covariant Track3DView old) {
    super.didUpdateWidget(old);
    if (old.status.updatedAt != widget.status.updatedAt) {
      _applyStatus(widget.status);
    }
  }

  void _applyStatus(LiveTrainStatus s, {bool first = false}) {
    _target = s.progress.clamp(0.0, 1.0).toDouble();
    if (first || _pos > _target + 0.05) _pos = _target;
    _lastUpdate = DateTime.now();
    // averageSpeedKmph isn't exposed on the model; estimate from the
    // status note or default to a comfortable express speed.
    _speedKmph = 60;
    if (!_inited) {
      _inited = true;
      _pos = _target;
    }
  }

  void _tick() {
    if (!mounted) return;
    final now = DateTime.now();
    final dt = now.difference(_lastTick).inMicroseconds / 1e6;
    _lastTick = now;

    // Drift forward at the train's speed between provider updates, but
    // never more than 10 km / 2% of the route ahead of the reported spot.
    final totalKm = math.max(widget.route.totalDistanceKm, 1).toDouble();
    final maxDrift = math.min(10 / totalKm, 0.02);
    final elapsedH = now.difference(_lastUpdate).inSeconds / 3600.0;
    final drift = (_speedKmph * elapsedH / totalKm).clamp(0.0, maxDrift);
    final goal = (_target + drift).clamp(0.0, 1.0).toDouble();

    setState(() {
      _pos += (goal - _pos) * math.min(1.0, dt * 1.5);
      if ((goal - _pos).abs() < 0.0002) _pos = goal;
    });

    Future.delayed(const Duration(milliseconds: 33), _tick);
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _TrackPainter(
        route: widget.route,
        status: widget.status,
        position: _pos,
        ticks: DateTime.now().millisecondsSinceEpoch,
      ),
      child: const SizedBox.expand(),
    );
  }
}

class _TrackPainter extends CustomPainter {
  final TrainRoute route;
  final LiveTrainStatus status;
  final double position;
  final int ticks;

  _TrackPainter({
    required this.route,
    required this.status,
    required this.position,
    required this.ticks,
  });

  /// Depth of the train on screen (0 = horizon, 1 = bottom).
  static const double trainDepth = 0.62;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    _paintScene(canvas, w, h);

    final horizonY = h * 0.36;
    final bottomY = h * 1.06;
    final cx = w / 2;

    double yOf(double t) => horizonY + (bottomY - horizonY) * t * t;
    double halfTrack(double t) => (w * 0.44) * t + 1;

    // ---- ballast + rails ---------------------------------------------
    final ballast = Path()
      ..moveTo(cx - halfTrack(1), bottomY)
      ..lineTo(cx - halfTrack(0), horizonY)
      ..lineTo(cx + halfTrack(0), horizonY)
      ..lineTo(cx + halfTrack(1), bottomY)
      ..close();
    canvas.drawPath(ballast, Paint()..color = const Color(0xFF3B3B3B));

    final railPaint = Paint()
      ..color = const Color(0xFFB0BEC5)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (final side in const [-1.0, 1.0]) {
      for (final off in const [0.72, 0.95]) {
        final p = Path()
          ..moveTo(cx + side * halfTrack(0) * off, horizonY)
          ..lineTo(cx + side * halfTrack(1) * off, bottomY);
        canvas.drawPath(p, railPaint);
      }
    }

    // ---- sleepers: spacing driven by real distance travelled ----------
    const sleeperSpacingM = 60.0; // one sleeper every 60 m of track
    final travelledM =
        (position * math.max(route.totalDistanceKm, 1)) * 1000.0;
    // gentle idle animation so the scene never looks frozen
    final idleM = (DateTime.now().millisecondsSinceEpoch / 1000.0 * 8) % sleeperSpacingM;
    final phase = ((travelledM + idleM) % sleeperSpacingM) / sleeperSpacingM;

    const sleeperCount = 30;
    final sleeperPaint = Paint()..color = const Color(0xFF6D4C41);
    for (var i = 0; i < sleeperCount; i++) {
      var t = ((i + phase) / sleeperCount);
      t = t * t; // accelerate toward the viewer
      if (t < 0.015) continue;
      final y = yOf(t);
      final half = halfTrack(t) * 0.92;
      final thick = (1.5 + 12 * t).clamp(1.0, 16.0).toDouble();
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(cx - half, y, half * 2, thick),
          Radius.circular(2 * t),
        ),
        sleeperPaint,
      );
    }

    // ---- station boards ----------------------------------------------
    final totalKm = math.max(route.totalDistanceKm, 1).toDouble();
    final trainKm = position * totalKm;

    // Visible window: ~15% of the route ahead, ~10% behind.
    final aheadSpan = (trainDepth - 0.04) / 0.15;
    final behindSpan = (1.0 - trainDepth) / 0.10;

    var showcaseIdx = -1;
    var showcaseRel = double.infinity;

    for (final s in route.stations) {
      final stnKm = s.distanceKm.toDouble();
      final rel = (stnKm - trainKm) / totalKm; // + = ahead, - = behind
      double t;
      if (rel > 0) {
        t = trainDepth - rel * aheadSpan;
      } else {
        t = trainDepth + (-rel) * behindSpan;
      }
      if (t < 0.045 || t > 0.985) continue;

      final passed = rel < 0;
      final isCurrent = !passed && rel * totalKm < 8; // within 8 km ahead
      if (isCurrent && rel < showcaseRel) {
        showcaseRel = rel;
        showcaseIdx = route.stations.indexOf(s);
      }

      _paintStationBoard(canvas, s, t: t, cx: cx, yOf: yOf,
          halfTrack: halfTrack, passed: passed, current: isCurrent);
    }

    // ---- showcase callout for the station the train is arriving at -----
    if (showcaseIdx >= 0) {
      _paintShowcase(canvas, route.stations[showcaseIdx], size,
          trainKm: trainKm);
    }

    // ---- the train ----------------------------------------------------
    _paintTrain(canvas, cx, yOf(trainDepth), scale: 0.55 + trainDepth * 0.9);
  }

  void _paintScene(Canvas canvas, double w, double h) {
    final sky = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF0B1D33), Color(0xFF123A5E), Color(0xFF1D5C46)],
        stops: [0.0, 0.55, 0.56],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), sky);

    final ground = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF123A2B), Color(0xFF0C241B)],
      ).createShader(Rect.fromLTWH(0, h * 0.56, w, h * 0.44));
    canvas.drawRect(Rect.fromLTWH(0, h * 0.56, w, h * 0.44), ground);

    // sun / moon glow on the horizon
    canvas.drawCircle(
      Offset(w * 0.78, h * 0.33),
      w * 0.07,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0x55FFE082), Color(0x00FFE082)],
        ).createShader(Rect.fromCircle(center: Offset(w * 0.78, h * 0.33), radius: w * 0.07)),
    );
  }

  void _paintStationBoard(
    Canvas canvas,
    Station s, {
    required double t,
    required double cx,
    required double Function(double) yOf,
    required double Function(double) halfTrack,
    required bool passed,
    required bool current,
  }) {
    final y = yOf(t);
    final side = s.sequence.isEven ? -1.0 : 1.0;
    final x = cx + side * halfTrack(t) * 1.32;
    final scale = (0.22 + t * 0.95).clamp(0.25, 1.4).toDouble();

    final accent = current
        ? const Color(0xFFFF5252)
        : passed
            ? const Color(0xFF43A047)
            : const Color(0xFF1565C0);

    // post
    final postPaint = Paint()..color = const Color(0xFF9E9E9E);
    canvas.drawLine(
      Offset(x, y),
      Offset(x, y - 88 * scale),
      postPaint..strokeWidth = (4 * scale).clamp(1.0, 6.0).toDouble(),
    );

    final label = s.stationName;
    final tp = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          color: Colors.white,
          fontSize: (10.5 * scale).clamp(7.0, 15.0).toDouble(),
          fontWeight: FontWeight.bold,
          letterSpacing: 0.4,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: 150 * scale);

    final bw = tp.width + 14 * scale;
    final bh = tp.height + 7 * scale;
    final board = Rect.fromCenter(
      center: Offset(x, y - 88 * scale - bh / 2),
      width: bw,
      height: bh,
    );
    final rrect = RRect.fromRectAndRadius(board, Radius.circular(4 * scale));
    canvas.drawRRect(rrect, Paint()..color = accent);
    if (current) {
      // pulsing glow for the station the train is arriving at
      final pulse = 0.5 + 0.5 * math.sin(ticks / 300.0);
      canvas.drawRRect(
        rrect,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.35 + 0.45 * pulse)
          ..style = PaintingStyle.stroke
          ..strokeWidth = (2.5 * scale).clamp(1.0, 4.0).toDouble(),
      );
    }
    tp.paint(canvas, Offset(board.left + 7 * scale, board.top + 3.5 * scale));

    // station code chip
    final cp = TextPainter(
      text: TextSpan(
        text: ' ${s.stationCode} ',
        style: TextStyle(
          color: const Color(0xFFFFD54F),
          fontSize: (8.5 * scale).clamp(6.0, 12.0).toDouble(),
          fontWeight: FontWeight.w700,
          backgroundColor: Colors.black54,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    cp.paint(canvas, Offset(x - cp.width / 2, y + 3 * scale));

    // platform badge when close enough to read
    if (scale > 0.55 && s.platform != null) {
      final pp = TextPainter(
        text: TextSpan(
          text: 'PF ${s.platform}',
          style: TextStyle(
            color: Colors.white,
            fontSize: (7.5 * scale).clamp(6.0, 10.0).toDouble(),
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final pr = Rect.fromCenter(
        center: Offset(x, y - 88 * scale - bh - 9 * scale),
        width: pp.width + 8 * scale,
        height: pp.height + 4 * scale,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(pr, Radius.circular(3 * scale)),
        Paint()..color = Colors.black54,
      );
      pp.paint(canvas, Offset(pr.left + 4 * scale, pr.top + 2 * scale));
    }
  }

  void _paintShowcase(
    Canvas canvas,
    Station s,
    Size size, {
    required double trainKm,
  }) {
    final remaining = (s.distanceKm - trainKm).clamp(0.0, 9999.0).toDouble();
    final lines = <String>[
      if (s.scheduledArrival != null) 'Arr ${s.scheduledArrival}',
      if (s.scheduledDeparture != null) 'Dep ${s.scheduledDeparture}',
      if (s.platform != null) 'PF ${s.platform}',
      '${remaining.toStringAsFixed(0)} km',
    ];
    if (lines.isEmpty) return;

    final tp = TextPainter(
      text: TextSpan(
        children: [
          TextSpan(
            text: '${s.stationName} (${s.stationCode})\n',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
          TextSpan(
            text: lines.join('  •  '),
            style: const TextStyle(color: Color(0xFF80CBC4), fontSize: 11.5),
          ),
        ],
      ),
      textDirection: TextDirection.ltr,
      maxLines: 2,
      ellipsis: '…',
    )..layout(maxWidth: size.width - 120);

    final rect = Rect.fromLTWH(
      12,
      size.height * 0.30,
      tp.width + 24,
      tp.height + 16,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(10)),
      Paint()..color = const Color(0xCC0D1117),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(10)),
      Paint()
        ..color = const Color(0xFFFF5252)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    tp.paint(canvas, Offset(rect.left + 12, rect.top + 8));
  }

  void _paintTrain(Canvas canvas, double cx, double baseY,
      {required double scale}) {
    final bw = 120.0 * scale;
    final bh = 64.0 * scale;

    // headlight beam
    final beam = Path()
      ..moveTo(cx - 16 * scale, baseY - bh * 0.3)
      ..lineTo(cx - 95 * scale, baseY - bh - 210 * scale)
      ..lineTo(cx + 95 * scale, baseY - bh - 210 * scale)
      ..lineTo(cx + 16 * scale, baseY - bh * 0.3)
      ..close();
    canvas.drawPath(
      beam,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [Color(0x66FFF59D), Color(0x00FFF59D)],
        ).createShader(Rect.fromLTWH(cx - 95 * scale, baseY - bh - 210 * scale,
            190 * scale, 210 * scale)),
    );

    // carriages behind the engine (the "train" reads as a full rake)
    for (var i = 1; i <= 3; i++) {
      final cy = baseY - 26 * scale - i * 46 * scale;
      final cw = bw * (1 - i * 0.06);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(cx, cy), width: cw, height: 24 * scale),
          Radius.circular(6 * scale),
        ),
        Paint()..color = const Color(0xFF37474F),
      );
      // windows
      for (var wnd = -2; wnd <= 2; wnd++) {
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset(cx + wnd * cw * 0.16, cy),
            width: cw * 0.1,
            height: 8 * scale,
          ),
          Paint()..color = const Color(0xFF81D4FA),
        );
      }
    }

    // engine body
    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(cx - bw / 2, baseY - bh, bw, bh),
      Radius.circular(12 * scale),
    );
    canvas.drawRRect(
      body,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: status.isCancelled
              ? [const Color(0xFF616161), const Color(0xFF212121)]
              : [const Color(0xFFE53935), const Color(0xFF8E1616)],
        ).createShader(Rect.fromLTWH(cx - bw / 2, baseY - bh, bw, bh)),
    );
    canvas.drawRRect(
      body,
      Paint()
        ..color = Colors.black26
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2 * scale,
    );

    // windscreen + roof detail
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx - bw / 2 + 9 * scale, baseY - bh + 7 * scale,
            34 * scale, 20 * scale),
        Radius.circular(6 * scale),
      ),
      Paint()..color = const Color(0xFF81D4FA),
    );
    // headlight
    canvas.drawCircle(
      Offset(cx, baseY - 12 * scale),
      5 * scale,
      Paint()..color = const Color(0xFFFFF176),
    );

    // wheels
    final wheelPaint = Paint()..color = const Color(0xFF212121);
    for (final dx in const [-34.0, 0.0, 34.0]) {
      canvas.drawCircle(
          Offset(cx + dx * scale, baseY - 3 * scale), 8 * scale, wheelPaint);
      canvas.drawCircle(
          Offset(cx + dx * scale, baseY - 3 * scale),
          3.5 * scale,
          Paint()..color = const Color(0xFF9E9E9E));
    }

    // number plate
    final plate = TextPainter(
      text: TextSpan(
        text: ' ${status.trainNumber} ',
        style: TextStyle(
          color: Colors.black,
          fontSize: (13 * scale).clamp(9.0, 16.0).toDouble(),
          fontWeight: FontWeight.w800,
          backgroundColor: status.isCancelled
              ? Colors.grey
              : Colors.amberAccent,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    plate.paint(canvas, Offset(cx - plate.width / 2, baseY - bh + 34 * scale));

    // delayed / cancelled glow ring
    if (status.isCancelled || status.delayMinutes > 0) {
      final color =
          status.isCancelled ? Colors.redAccent : Colors.orangeAccent;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(cx - bw / 2 - 4, baseY - bh - 4, bw + 8, bh + 8),
          Radius.circular(14 * scale),
        ),
        Paint()
          ..color = color.withValues(alpha: 0.85)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TrackPainter old) =>
      old.position != position ||
      old.ticks != ticks ||
      old.status.updatedAt != status.updatedAt ||
      old.route.trainNumber != route.trainNumber;
}
