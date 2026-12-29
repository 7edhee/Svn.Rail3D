import 'package:material_ui/material_ui.dart';

import '../data/api_service.dart';
import '../settings.dart';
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
  late final RailKitApi _api;
  final List<String> _favorites = [];

  @override
  void initState() {
    super.initState();
    _api = RailKitApi();
    RailKitApi.fromPrefs().then((a) {
      if (mounted) setState(() => _api.apiKeyOverride(a.hasCustomKey ? a.apiKey : null));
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

    return ValueListenableBuilder<AppIconStyle>(
      valueListenable: AppSettings.iconStyle,
      builder: (context, style, _) {
        Widget navIcon(String name, {bool selected = false}) =>
            Icon(appIcon(name, style, selected: selected));

        return Scaffold(
          body: SafeArea(child: pages[_index]),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (i) => setState(() => _index = i),
            destinations: [
              NavigationDestination(
                icon: navIcon('train'),
                selectedIcon: navIcon('train', selected: true),
                label: 'Live',
              ),
              NavigationDestination(
                icon: navIcon('search'),
                selectedIcon: navIcon('search', selected: true),
                label: 'Search',
              ),
              NavigationDestination(
                icon: navIcon('star'),
                selectedIcon: navIcon('star', selected: true),
                label: 'Favorites',
              ),
              NavigationDestination(
                icon: navIcon('settings'),
                selectedIcon: navIcon('settings', selected: true),
                label: 'Settings',
              ),
            ],
          ),
        );
      },
    );
  }
}
