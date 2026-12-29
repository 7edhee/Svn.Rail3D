import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/api_service.dart';
import '../models.dart';
import '../widgets/track3d.dart';

/// Full-screen live 3D track view. Auto-refreshes every 30 seconds.
class TrackScreen extends StatefulWidget {
  final TrainRoute route;
  final LiveTrainStatus status;

  const TrackScreen({super.key, required this.route, required this.status});

  @override
  State<TrackScreen> createState() => _TrackScreenState();
}

class _TrackScreenState extends State<TrackScreen> {
  late LiveTrainStatus _status;
  late TrainRoute _route;
  Timer? _timer;
  RailRadarApi? _api;

  @override
  void initState() {
    super.initState();
    _status = widget.status;
    _route = widget.route;
    RailRadarApi.fromPrefs().then((a) {
      if (mounted) setState(() => _api = a);
    });
    _timer = Timer.periodic(const Duration(seconds: 30), (_) => _refresh());
  }

  Future<void> _refresh() async {
    final api = _api;
    if (api == null) return;
    try {
      final status = await api.getLiveStatus(_route.trainNumber);
      final route = await api.getRoute(_route.trainNumber);
      if (!mounted) return;
      setState(() {
        _status = status;
        _route = route;
      });
    } catch (_) {
      /* keep last known state */
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final delayed = _status.delayMinutes > 0;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Track3DView(route: _route, status: _status),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const CircleAvatar(
                          radius: 18,
                          backgroundColor: Colors.black54,
                          child: Icon(Icons.arrow_back, size: 18),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${_status.trainName} (${_status.trainNumber})',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                _status.isCancelled
                                    ? 'CANCELLED'
                                    : delayed
                                        ? 'DELAYED +${_status.delayMinutes} min'
                                        : 'ON TIME • auto-refresh 30s',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: _status.isCancelled
                                      ? Colors.redAccent
                                      : delayed
                                          ? Colors.orangeAccent
                                          : Colors.greenAccent,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.radio_button_checked,
                                size: 14, color: Colors.redAccent),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                '${_status.currentStation} (${_status.currentStationCode})',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Text(
                              _status.nextStation == null
                                  ? '→ destination'
                                  : '→ ${_status.nextStation}',
                              style: const TextStyle(color: Colors.cyanAccent),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: _status.progress.clamp(0.0, 1.0).toDouble(),
                                  minHeight: 6,
                                  backgroundColor: Colors.white12,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${(_status.progress * 100).round()}% • ${_route.totalDistanceKm} km',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
