import 'package:material_ui/material_ui.dart';

import '../data/api_service.dart';
import 'track_screen.dart';

class FavoritesScreen extends StatelessWidget {
  final RailRadarApi api;
  final List<String> favorites;
  final void Function(String trainNumber) onRemove;

  const FavoritesScreen({
    super.key,
    required this.api,
    required this.favorites,
    required this.onRemove,
  });

  Future<void> _open(BuildContext context, String trainNumber) async {
    final route = await api.getRoute(trainNumber);
    final status = await api.getLiveStatus(trainNumber);
    if (!context.mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => TrackScreen(route: route, status: status)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Favorites',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          if (favorites.isEmpty)
            const Expanded(
              child: Center(
                child: Text('No favorites yet.\nStar a train from the Live tab.',
                    textAlign: TextAlign.center),
              ),
            )
          else
            Expanded(
              child: ListView.separated(
                itemCount: favorites.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, i) {
                  final number = favorites[i];
                  return ListTile(
                    onTap: () => _open(context, number),
                    leading: const Icon(Icons.star, color: Colors.amber),
                    title: Text('Train $number'),
                    subtitle: const Text('Tap for live 3D tracking'),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => onRemove(number),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
