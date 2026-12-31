import 'package:material_ui/material_ui.dart';

import '../widgets/screen_header.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.isDarkMode,
    required this.onDarkModeChanged,
  });

  final bool isDarkMode;
  final ValueChanged<bool> onDarkModeChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        children: [
          const ScreenHeader(
            title: 'Settings',
            subtitle: 'Make MedCabinet feel right for you.',
            icon: Icons.settings_outlined,
          ),
          const SizedBox(height: 24),
          Text(
            'Appearance',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Card(
            child: SwitchListTile(
              value: isDarkMode,
              onChanged: onDarkModeChanged,
              secondary: Icon(
                isDarkMode
                    ? Icons.dark_mode_outlined
                    : Icons.light_mode_outlined,
                color: colors.primary,
              ),
              title: const Text('Dark appearance'),
              subtitle: const Text('Use the darker color theme in the app.'),
            ),
          ),
          const SizedBox(height: 22),
          Text(
            'About and privacy',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Card(
            child: const ListTile(
              leading: Icon(Icons.lock_outline),
              title: Text('Stored on this device'),
              subtitle: Text(
                'Your medicine cabinet stays in local app storage. It is not synced to an account.',
              ),
              isThreeLine: true,
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: const ListTile(
              leading: Icon(Icons.info_outline),
              title: Text('MedCabinet'),
              subtitle: Text(
                'A simple household medicine organizer. Alerts are informational and are not dosing reminders.',
              ),
              isThreeLine: true,
            ),
          ),
        ],
      ),
    );
  }
}
