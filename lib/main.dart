import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';

void main() => runApp(const SvnRail3DApp());

class SvnRail3DApp extends StatelessWidget {
  const SvnRail3DApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Svn.Rail3D',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE53935),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF0D1117),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Color(0xFF30363D)),
          ),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
