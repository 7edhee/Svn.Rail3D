import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Icon style options for the app chrome (bottom nav, action buttons).
enum AppIconStyle { filled, outlined, rounded, sharp }

/// App-wide settings persisted in SharedPreferences and exposed as
/// ValueNotifiers so any screen rebuilds when they change.
class AppSettings {
  static final ValueNotifier<ThemeMode> themeMode =
      ValueNotifier<ThemeMode>(ThemeMode.system);
  static final ValueNotifier<AppIconStyle> iconStyle =
      ValueNotifier<AppIconStyle>(AppIconStyle.filled);

  static bool _loaded = false;

  static Future<void> load() async {
    if (_loaded) return;
    _loaded = true;
    final p = await SharedPreferences.getInstance();
    final t = p.getInt('themeMode');
    if (t != null && t >= 0 && t < ThemeMode.values.length) {
      themeMode.value = ThemeMode.values[t];
    }
    final i = p.getInt('iconStyle');
    if (i != null && i >= 0 && i < AppIconStyle.values.length) {
      iconStyle.value = AppIconStyle.values[i];
    }
  }

  static Future<void> setThemeMode(ThemeMode mode) async {
    themeMode.value = mode;
    final p = await SharedPreferences.getInstance();
    await p.setInt('themeMode', mode.index);
  }

  static Future<void> setIconStyle(AppIconStyle style) async {
    iconStyle.value = style;
    final p = await SharedPreferences.getInstance();
    await p.setInt('iconStyle', style.index);
  }
}

/// Resolves a logical icon name to the [IconData] for the given style.
/// [variant] is 'nav' (bottom nav), 'action' or 'star'.
IconData appIcon(
  String name,
  AppIconStyle style, {
  bool selected = false,
}) {
  switch (style) {
    case AppIconStyle.filled:
      switch (name) {
        case 'train':
          return Icons.train;
        case 'search':
          return Icons.search;
        case 'star':
          return selected ? Icons.star : Icons.star_outline;
        case 'settings':
          return selected ? Icons.settings : Icons.settings_outlined;
        case 'location':
          return Icons.location_on;
        case 'view3d':
          return Icons.view_in_ar;
        default:
          return Icons.circle;
      }
    case AppIconStyle.outlined:
      switch (name) {
        case 'train':
          return Icons.train_outlined;
        case 'search':
          return Icons.search;
        case 'star':
          return Icons.star_outline;
        case 'settings':
          return Icons.settings_outlined;
        case 'location':
          return Icons.location_on_outlined;
        case 'view3d':
          return Icons.view_in_ar_outlined;
        default:
          return Icons.circle_outlined;
      }
    case AppIconStyle.rounded:
      switch (name) {
        case 'train':
          return Icons.train_rounded;
        case 'search':
          return Icons.search_rounded;
        case 'star':
          return selected ? Icons.star_rounded : Icons.star_outline_rounded;
        case 'settings':
          return selected ? Icons.settings_rounded : Icons.settings_outlined;
        case 'location':
          return Icons.location_on_rounded;
        case 'view3d':
          return Icons.view_in_ar_rounded;
        default:
          return Icons.circle_rounded;
      }
    case AppIconStyle.sharp:
      switch (name) {
        case 'train':
          return Icons.train_sharp;
        case 'search':
          return Icons.search_sharp;
        case 'star':
          return selected ? Icons.star_sharp : Icons.star_outline_sharp;
        case 'settings':
          return selected ? Icons.settings_sharp : Icons.settings_outlined;
        case 'location':
          return Icons.location_on_sharp;
        case 'view3d':
          return Icons.view_in_ar_sharp;
        default:
          return Icons.circle_sharp;
      }
  }
}
