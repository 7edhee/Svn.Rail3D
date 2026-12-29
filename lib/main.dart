import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';
import 'settings.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppSettings.load();
  runApp(const SvnRail3DApp());
}

class SvnRail3DApp extends StatelessWidget {
  const SvnRail3DApp({super.key});

  ThemeData _build(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFFE53935),
      brightness: brightness,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: brightness == Brightness.dark
          ? const Color(0xFF0D1117)
          : const Color(0xFFF6F8FA),
      inputDecorationTheme: InputDecorationTheme(
        border: const OutlineInputBorder(),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(
            color: brightness == Brightness.dark
                ? const Color(0xFF30363D)
                : const Color(0xFFD0D7DE),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: AppSettings.themeMode,
      builder: (context, mode, _) => MaterialApp(
        title: 'Svn.Rail3D',
        debugShowCheckedModeBanner: false,
        theme: _build(Brightness.light),
        darkTheme: _build(Brightness.dark),
        themeMode: mode,
        home: const HomeScreen(),
      ),
    );
  }
}
