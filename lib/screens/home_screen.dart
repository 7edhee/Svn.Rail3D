import 'package:material_ui/material_ui.dart';

import '../data/api_service.dart';
import 'favorites_screen.dart';
import 'live_screen.dart';
import 'search_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;
  late final RailRadarApi _api;
  final List<String> _favorites = [];

  @override
  void initState() {
    super.initState();
    _api = RailRadarApi();
    RailRadarApi.fromPrefs().then((a) {
      if (mounted) setState(() => _api.apiKey = a.apiKey);
    });
  }

  void _toggleFavorite(String trainNumber) {
    setState(() {
      if (_favorites.contains(trainNumber)) {
        _favorites.remove(trainNumber);
      } else {
        _favorites.add(trainNumber);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      LiveScreen(
        api: _api,
        favorites: _favorites,
        onToggleFavorite: _toggleFavorite,
      ),
      SearchScreen(api: _api),
      FavoritesScreen(
        api: _api,
        favorites: _favorites,
        onRemove: _toggleFavorite,
      ),
      SettingsScreen(api: _api),
    ];

    return Scaffold(
      body: SafeArea(child: pages[_index]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.train_outlined),
            selectedIcon: Icon(Icons.train),
            label: 'Live',
          ),
          NavigationDestination(
            icon: Icon(Icons.search),
            label: 'Search',
          ),
          NavigationDestination(
            icon: Icon(Icons.star_outline),
            selectedIcon: Icon(Icons.star),
            label: 'Favorites',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
