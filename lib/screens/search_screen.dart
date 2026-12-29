import 'package:material_ui/material_ui.dart';

import '../data/api_service.dart';
import '../models.dart';
import 'track_screen.dart';

class SearchScreen extends StatefulWidget {
  final RailRadarApi api;

  const SearchScreen({super.key, required this.api});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _from = TextEditingController(text: 'NDLS');
  final _to = TextEditingController(text: 'PNBE');
  List<TrainSearchResult>? _results;
  bool _loading = false;

  Future<void> _search() async {
    final from = _from.text.trim().toUpperCase();
    final to = _to.text.trim().toUpperCase();
    if (from.isEmpty || to.isEmpty) return;
    setState(() {
      _loading = true;
      _results = null;
    });
    try {
      final results = await widget.api.searchBetween(from, to);
      if (!mounted) return;
      setState(() {
        _results = results;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _results = [];
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    _from.dispose();
    _to.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Trains between stations',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _from,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                    labelText: 'From (station code)',
                    hintText: 'NDLS',
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Icon(Icons.arrow_forward, color: Colors.redAccent),
              ),
              Expanded(
                child: TextField(
                  controller: _to,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                    labelText: 'To (station code)',
                    hintText: 'PNBE',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed: _loading ? null : _search,
            icon: _loading
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.search),
            label: Text(_loading ? 'Searching…' : 'Find trains'),
          ),
          const SizedBox(height: 12),
          if (_results != null && _results!.isEmpty && !_loading)
            const Expanded(
              child: Center(
                child: Text('No trains found for that pair.'),
              ),
            ),
          if (_results != null && _results!.isNotEmpty)
            Expanded(
              child: ListView.separated(
                itemCount: _results!.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, i) {
                  final t = _results![i];
                  return ListTile(
                    onTap: () async {
                      final route =
                          await widget.api.getRoute(t.trainNumber);
                      final status =
                          await widget.api.getLiveStatus(t.trainNumber);
                      if (!context.mounted) return;
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              TrackScreen(route: route, status: status),
                        ),
                      );
                    },
                    leading: const Icon(Icons.train, color: Colors.redAccent),
                    title: Text(
                      '${t.trainName} (${t.trainNumber})',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      '${t.source} → ${t.destination} • ${t.departureTime} - ${t.arrivalTime} • ${t.travelDuration}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    trailing: const Icon(Icons.view_in_ar, size: 18),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
