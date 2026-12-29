import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models.dart';

/// A pseudo-3D view of the railway track: rails converge to a horizon,
/// sleepers scroll past, station boards glide by and the train runs along
/// the line according to live progress. Pure CustomPainter — no map key
/// or graphics package required.
class Track3DView extends StatefulWidget {
  final TrainRoute route;
  final LiveTrainStatus status;

  const Track3DView({super.key, required this.route, required this.status});

  @override
  State<Track3DView> createState() => _Track3DViewState();
}

class _Track3DViewState extends State<Track3DView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 60),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) => CustomPaint(
        painter: _TrackPainter(
          scroll: _ctrl.value,
          route: widget.route,
          status: widget.status,
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _TrackPainter extends CustomPainter {
  final double scroll;
  final TrainRoute route;
  final LiveTrainStatus status;

  _TrackPainter({
    required this.scroll,
    required this.route,
    required this.status,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // ---- sky / ground -------------------------------------------------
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

    // ---- perspective helpers -----------------------------------------
    final horizonY = h * 0.42;
    final bottomY = h * 1.02;
    final cx = w / 2;

    // t: 0 at horizon, 1 at the bottom of the screen (viewer).
    double yOf(double t) => horizonY + (bottomY - horizonY) * t * t;
    double halfTrack(double t) => (w * 0.42) * t + 1;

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

    // ---- sleepers (scroll with the train) -----------------------------
    const sleeperCount = 26;
    final sleeperPaint = Paint()..color = const Color(0xFF6D4C41);
    for (var i = 0; i < sleeperCount; i++) {
      var t = ((i / sleeperCount) + scroll) % 1.0;
      t = t * t; // accelerate toward the viewer
      if (t < 0.02) continue;
      final y = yOf(t);
      final half = halfTrack(t) * 0.92;
      final thick = (1.5 + 10 * t).clamp(1.0, 14.0).toDouble();
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(cx - half, y, half * 2, thick),
          Radius.circular(2 * t),
        ),
        sleeperPaint,
      );
    }

    // ---- station boards ----------------------------------------------
    final stations = route.stations;
    if (stations.isNotEmpty) {
      final boardPaint = Paint()..color = const Color(0xFF1565C0);
      final boardBorder = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;
      final postPaint = Paint()..color = const Color(0xFF9E9E9E);

      for (var i = 0; i < stations.length; i++) {
        // Boards approach based on the train's live position + slow drift.
        final rel =
            (i - (status.progress * stations.length) - scroll * 2.0) %
                stations.length;
        final t = 1.0 - rel / stations.length;
        if (t <= 0.05 || t >= 0.97) continue;

        final y = yOf(t);
        final x = cx + (i.isEven ? -1 : 1) * halfTrack(t) * 1.35;
        final scale = (0.25 + t * 0.95);

        // post
        canvas.drawLine(
          Offset(x, y),
          Offset(x, y - 90 * scale),
          postPaint..strokeWidth = (4 * scale).clamp(1.0, 6.0).toDouble(),
        );

        final label = stations[i].stationName;
        final tp = TextPainter(
          text: TextSpan(
            text: label,
            style: TextStyle(
              color: Colors.white,
              fontSize: (11 * scale).clamp(7.0, 15.0).toDouble(),
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
          textDirection: TextDirection.ltr,
          maxLines: 1,
          ellipsis: '…',
        )..layout(maxWidth: 150 * scale);

        final bw = tp.width + 16 * scale;
        final bh = tp.height + 8 * scale;
        final board = Rect.fromCenter(
          center: Offset(x, y - 90 * scale - bh / 2),
          width: bw,
          height: bh,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(board, Radius.circular(4 * scale)),
          boardPaint,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(board, Radius.circular(4 * scale)),
          boardBorder,
        );
        tp.paint(
          canvas,
          Offset(board.left + 8 * scale, board.top + 4 * scale),
        );

        // station code chip
        final cp = TextPainter(
          text: TextSpan(
            text: stations[i].stationCode,
            style: TextStyle(
              color: Colors.amberAccent,
              fontSize: (9 * scale).clamp(6.0, 12.0).toDouble(),
              fontWeight: FontWeight.w600,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        cp.paint(canvas, Offset(x - cp.width / 2, y + 4 * scale));
      }
    }

    // ---- train --------------------------------------------------------
    _drawTrain(canvas, cx, h);
  }

  void _drawTrain(Canvas canvas, double cx, double h) {
    final baseY = h * 0.86;
    const bw = 120.0;
    const bh = 64.0;

    // headlight beam
    final beam = Path()
      ..moveTo(cx - 18, baseY)
      ..lineTo(cx - 90, baseY - 190)
      ..lineTo(cx + 90, baseY - 190)
      ..lineTo(cx + 18, baseY)
      ..close();
    canvas.drawPath(
      beam,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [Color(0x66FFF59D), Color(0x00FFF59D)],
        ).createShader(Rect.fromLTWH(cx - 90, baseY - 190, 180, 190)),
    );

    // body
    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(cx - bw / 2, baseY - bh, bw, bh),
      const Radius.circular(12),
    );
    canvas.drawRRect(
      body,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFE53935), Color(0xFF8E1616)],
        ).createShader(Rect.fromLTWH(cx - bw / 2, baseY - bh, bw, bh)),
    );
    canvas.drawRRect(
      body,
      Paint()
        ..color = Colors.black26
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    // windscreen + windows
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx - bw / 2 + 10, baseY - bh + 8, 34, 20),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0xFF81D4FA),
    );
    for (var i = 0; i < 3; i++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(cx - 4 + i * 22, baseY - bh + 8, 16, 18),
          const Radius.circular(4),
        ),
        Paint()..color = const Color(0xFFB3E5FC),
      );
    }

    // wheels
    final wheelPaint = Paint()..color = const Color(0xFF212121);
    for (final dx in const [-34.0, 0.0, 34.0]) {
      canvas.drawCircle(Offset(cx + dx, baseY - 4), 9, wheelPaint);
      canvas.drawCircle(
        Offset(cx + dx, baseY - 4),
        4,
        Paint()..color = const Color(0xFF9E9E9E),
      );
    }

    // number plate
    final plate = TextPainter(
      text: TextSpan(
        text: ' ${status.trainNumber} ',
        style: const TextStyle(
          color: Colors.black,
          fontSize: 13,
          fontWeight: FontWeight.w800,
          backgroundColor: Colors.amberAccent,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    plate.paint(canvas, Offset(cx - plate.width / 2, baseY - bh + 34));

    // status glow when delayed / cancelled
    if (status.isCancelled || status.delayMinutes > 0) {
      final color = status.isCancelled ? Colors.redAccent : Colors.orangeAccent;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(cx - bw / 2 - 4, baseY - bh - 4, bw + 8, bh + 8),
          const Radius.circular(14),
        ),
        Paint()
          ..color = color.withValues(alpha: 0.8)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TrackPainter old) =>
      old.scroll != scroll ||
      old.status.updatedAt != status.updatedAt ||
      old.route.trainNumber != route.trainNumber;
}

/// Small helper so the painter file can round doubles without importing
/// dart:math in the UI layer.
double clampDouble(double v, double lo, double hi) => math.max(lo, math.min(hi, v));
