import 'package:material_ui/material_ui.dart';

import '../data/api_service.dart';
import '../settings.dart';

class SettingsScreen extends StatefulWidget {
  final RailKitApi api;

  const SettingsScreen({super.key, required this.api});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _key;

  @override
  void initState() {
    super.initState();
    _key = TextEditingController(
        text: widget.api.hasCustomKey ? widget.api.apiKey : '');
  }

  @override
  void dispose() {
    _key.dispose();
    super.dispose();
  }

  Future<void> _saveKey() async {
    await widget.api.setApiKey(_key.text);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.api.hasCustomKey
              ? 'Custom RailKit API key saved'
              : 'Custom key removed — using built-in key',
        ),
      ),
    );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Settings',
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 16),

        // ------------------------------------------------------ appearance
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Appearance',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                const Text('Theme'),
                const SizedBox(height: 8),
                ValueListenableBuilder<ThemeMode>(
                  valueListenable: AppSettings.themeMode,
                  builder: (context, mode, _) => SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment(
                          value: ThemeMode.light,
                          label: Text('Light'),
                          icon: Icon(Icons.light_mode)),
                      ButtonSegment(
                          value: ThemeMode.dark,
                          label: Text('Dark'),
                          icon: Icon(Icons.dark_mode)),
                      ButtonSegment(
                          value: ThemeMode.system,
                          label: Text('System'),
                          icon: Icon(Icons.settings_suggest)),
                    ],
                    selected: {mode},
                    onSelectionChanged: (s) =>
                        AppSettings.setThemeMode(s.first),
                  ),
                ),
                const SizedBox(height: 16),
                const Text('Icon style'),
                const SizedBox(height: 8),
                ValueListenableBuilder<AppIconStyle>(
                  valueListenable: AppSettings.iconStyle,
                  builder: (context, style, _) => Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final s in AppIconStyle.values)
                        ChoiceChip(
                          label: Text(s.name[0].toUpperCase() + s.name.substring(1)),
                          avatar: Icon(appIcon('train', s, selected: true),
                              size: 18),
                          selected: style == s,
                          onSelected: (_) => AppSettings.setIconStyle(s),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // ------------------------------------------------------ api key
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.key,
                        color: widget.api.hasCustomKey
                            ? Colors.greenAccent
                            : Colors.cyanAccent),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        widget.api.hasCustomKey
                            ? 'Custom RailKit API key set'
                            : 'Using built-in RailKit key',
                        style:
                            const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'RailKit free tier: 50 requests / month. Routes are '
                  'cached and live lookups are cached for 60 s to protect '
                  'your quota.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _key,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Custom RailKit API key (optional)',
                    hintText: 'railkit_…',
                    helperText: 'Leave empty to use the built-in key',
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    FilledButton.icon(
                      onPressed: _saveKey,
                      icon: const Icon(Icons.save),
                      label: const Text('Save'),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      onPressed: widget.api.hasCustomKey
                          ? () async {
                              _key.clear();
                              await _saveKey();
                            }
                          : null,
                      child: const Text('Reset'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // ------------------------------------------------------ about
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text('About', style: TextStyle(fontWeight: FontWeight.w700)),
                SizedBox(height: 8),
                Text('Svn.Rail3D — version 2.1 beta'),
                SizedBox(height: 4),
                Text(
                  'Live Indian train tracking with a moving 3D track view '
                  'and station showcase. Data source: RailKit '
                  '(railkit.in, unofficial IRCTC API).',
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
