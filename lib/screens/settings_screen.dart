import 'package:material_ui/material_ui.dart';

import '../data/api_service.dart';

class SettingsScreen extends StatefulWidget {
  final RailRadarApi api;

  const SettingsScreen({super.key, required this.api});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _key;

  @override
  void initState() {
    super.initState();
    _key = TextEditingController(text: widget.api.apiKey ?? '');
  }

  @override
  void dispose() {
    _key.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    await widget.api.setApiKey(_key.text);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _key.text.trim().isEmpty
              ? 'API key removed — using demo data'
              : 'API key saved',
        ),
      ),
    );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final hasKey = widget.api.apiKey != null;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Settings',
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.key,
                        color: hasKey ? Colors.greenAccent : Colors.orangeAccent),
                    const SizedBox(width: 8),
                    Text(
                      hasKey ? 'RailRadar API key set' : 'No API key — demo mode',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _key,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'RailRadar API key',
                    hintText: 'Paste your key from railradar.in',
                    helperText: 'Free tier: 500 requests / month',
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    FilledButton.icon(
                      onPressed: _save,
                      icon: const Icon(Icons.save),
                      label: const Text('Save'),
                    ),
                    const SizedBox(width: 8),
                    if (hasKey)
                      OutlinedButton(
                        onPressed: () async {
                          _key.clear();
                          await _save();
                        },
                        child: const Text('Clear'),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text('About',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                SizedBox(height: 8),
                Text('Svn.Rail3D — version 2 beta'),
                SizedBox(height: 4),
                Text(
                  'Live Indian train tracking with a 3D track view. '
                  'Data source: api.railradar.in. Without a key the app '
                  'shows demo data.',
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
