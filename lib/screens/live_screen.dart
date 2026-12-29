import 'package:material_ui/material_ui.dart';

import '../data/api_service.dart';
import '../models.dart';
import '../settings.dart';
import 'track_screen.dart';

class LiveScreen extends StatefulWidget {
  final RailKitApi api;
  final List<String> favorites;
  final void Function(String trainNumber) onToggleFavorite;

  const LiveScreen({
    super.key,
    required this.api,
    required this.favorites,
    required this.onToggleFavorite,
  });

  @override
  State<LiveScreen> createState() => _LiveScreenState();
}

class _LiveScreenState extends State<LiveScreen> {
  final _controller = TextEditingController();
  LiveTrainStatus? _status;
  TrainRoute? _route;
  bool _loading = false;
  String? _error;

  Future<void> _track([String? trainNumber]) async {
    final number = (trainNumber ?? _controller.text).trim();
    if (number.isEmpty) {
      setState(() => _error = 'Enter a train number');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final status = await widget.api.getLiveStatus(number);
      final route = await widget.api.getRoute(number);
      if (!mounted) return;
      setState(() {
        _status = status;
        _route = route;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Could not load train $number';
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final status = _status;
    final route = _route;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text('Svn.Rail3D',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800, color: Colors.redAccent)),
              const Spacer(),
              ValueListenableBuilder<AppIconStyle>(
                valueListenable: AppSettings.iconStyle,
                builder: (context, style, _) => Icon(
                  appIcon('train', style, selected: true),
                  color: Colors.redAccent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Train number',
              hintText: 'e.g. 12951',
              prefixIcon: Icon(Icons.train),
            ),
            onSubmitted: (_) => _track(),
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed: _loading ? null : () => _track(),
            icon: _loading
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.location_on),
            label: Text(_loading ? 'Tracking…' : 'Track live'),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(_error!, style: const TextStyle(color: Colors.orangeAccent)),
          ],
          if (status != null && route != null) ...[
            const SizedBox(height: 14),
            _StatusCard(
              status: status,
              route: route,
              isFavorite: widget.favorites.contains(status.trainNumber),
              onFavorite: () => widget.onToggleFavorite(status.trainNumber),
              onRefresh: () => _track(status.trainNumber),
              onOpen3D: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => TrackScreen(route: route, status: status),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  final LiveTrainStatus status;
  final TrainRoute route;
  final bool isFavorite;
  final VoidCallback onFavorite;
  final VoidCallback onRefresh;
  final VoidCallback onOpen3D;

  const _StatusCard({
    required this.status,
    required this.route,
    required this.isFavorite,
    required this.onFavorite,
    required this.onRefresh,
    required this.onOpen3D,
  });

  @override
  Widget build(BuildContext context) {
    final delayed = status.delayMinutes > 0;

    // Distance-based "passed" marking — the provider timeline and the
    // stoppage route use different index spaces, so compare kilometres.
    final totalKm = route.totalDistanceKm > 0
        ? route.totalDistanceKm
        : (route.stations.isEmpty ? 1 : route.stations.last.distanceKm);
    final trainKm = status.progress * totalKm;

    return Expanded(
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          status.trainName,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          '${status.trainNumber} • ${status.source} → ${status.destination}',
                          style: Theme.of(context).textTheme.bodySmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: onFavorite,
                    icon: Icon(
                      isFavorite ? Icons.star : Icons.star_outline,
                      color: isFavorite ? Colors.amber : null,
                    ),
                  ),
                  IconButton(
                    onPressed: onRefresh,
                    icon: const Icon(Icons.refresh),
                    tooltip: 'Refresh (cached 60s)',
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _chip(
                    status.isCancelled
                        ? 'CANCELLED'
                        : status.isRunning
                            ? 'RUNNING'
                            : 'NOT RUNNING',
                    status.isCancelled
                        ? Colors.redAccent
                        : status.isRunning
                            ? Colors.greenAccent
                            : Colors.orangeAccent,
                  ),
                  if (delayed)
                    _chip('+${status.delayMinutes} min', Colors.orangeAccent)
                  else
                    _chip('ON TIME', Colors.greenAccent),
                  _chip(status.date, Colors.blueGrey),
                ],
              ),
              if (status.statusNote.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  status.statusNote,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: Colors.cyanAccent),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.radio_button_checked,
                      size: 16, color: Colors.redAccent),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Now at ${status.currentStation} (${status.currentStationCode})',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.arrow_forward,
                      size: 16, color: Colors.cyanAccent),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      status.nextStation == null
                          ? 'Approaching destination'
                          : 'Next: ${status.nextStation}'
                              '${status.estimatedArrivalNext != null ? ' • ETA ${status.estimatedArrivalNext}' : ''}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: LinearProgressIndicator(
                      value: status.progress.clamp(0.0, 1.0).toDouble(),
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${(status.progress * 100).round()}% • ${status.currentDistanceKm.toStringAsFixed(0)} km',
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: FilledButton.tonalIcon(
                  onPressed: onOpen3D,
                  icon: const Icon(Icons.view_in_ar),
                  label: const Text('Open 3D track view'),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView.separated(
                  itemCount: route.stations.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    final s = route.stations[i];
                    final passed = s.distanceKm <= trainKm;
                    final isCurrent = (s.distanceKm - trainKm).abs() < 8;
                    return ListTile(
                      dense: true,
                      leading: Icon(
                        isCurrent
                            ? Icons.radio_button_checked
                            : passed
                                ? Icons.check_circle
                                : Icons.circle_outlined,
                        size: 18,
                        color: isCurrent
                            ? Colors.redAccent
                            : passed
                                ? Colors.greenAccent
                                : Colors.grey,
                      ),
                      title: Text(
                        '${i + 1}. ${s.stationName} (${s.stationCode})',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        '${s.distanceKm} km • arr ${s.scheduledArrival ?? '--'}'
                        '${s.platform != null ? ' • PF ${s.platform}' : ''}'
                        '${s.delayMinutes > 0 ? ' • +${s.delayMinutes}m' : ''}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _chip(String label, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          border: Border.all(color: color.withValues(alpha: 0.6)),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style:
              TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700),
        ),
      );
}
