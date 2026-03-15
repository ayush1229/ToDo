import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'controllers/settings_controller.dart';
import '../data/models/settings_model.dart';
import '../../../core/services/backup_service.dart'; // Import BackupService

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(settingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: settingsAsync.when(
        data: (settings) {
          return ListView(
            children: [
              SwitchListTile(
                title: const Text('Dark Mode'),
                value: settings.isDarkMode,
                onChanged: (value) {
                  ref.read(settingsProvider.notifier).toggleDarkMode(value);
                },
              ),
              SwitchListTile(
                title: const Text('Reduce Motion'),
                subtitle: const Text('Reduce or disable animations for accessibility'),
                value: settings.reduceMotion,
                onChanged: (value) {
                  ref.read(settingsProvider.notifier).updateSettings(
                    _copySettings(settings, reduceMotion: value),
                  );
                },
              ),
              SwitchListTile(
                title: const Text('Enable Haptics'),
                subtitle: const Text('Vibration feedback when completing tasks'),
                value: settings.enableHaptics,
                onChanged: (value) {
                  ref.read(settingsProvider.notifier).updateSettings(
                    _copySettings(settings, enableHaptics: value),
                  );
                },
              ),
              SwitchListTile(
                title: const Text('Enable Sounds'),
                subtitle: const Text('Sound effects for gamification events'),
                value: settings.enableSounds,
                onChanged: (value) {
                  ref.read(settingsProvider.notifier).updateSettings(
                    _copySettings(settings, enableSounds: value),
                  );
                },
              ),
              SwitchListTile(
                title: const Text('Enable Confetti'),
                subtitle: const Text('Celebration animations for level-ups'),
                value: settings.enableConfetti,
                onChanged: (value) {
                  ref.read(settingsProvider.notifier).updateSettings(
                     _copySettings(settings, enableConfetti: value),
                  );
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.download),
                title: const Text('Backup Data'),
                subtitle: const Text('Export data to JSON'),
                onTap: () async {
                  try {
                    final path = await ref.read(backupServiceProvider).exportData();
                    if (context.mounted) {
                       ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(path != null ? 'Backup saved to $path' : 'Cancelled')),
                      );
                    }
                  } catch (e) {
                     if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
                     }
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.upload),
                title: const Text('Restore Data'),
                subtitle: const Text('Import data from JSON'),
                onTap: () async {
                   try {
                    final success = await ref.read(backupServiceProvider).importData();
                    if (context.mounted) {
                       ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(success ? 'Restored successfully! Restart app.' : 'Cancelled')),
                      );
                    }
                  } catch (e) {
                     if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
                     }
                  }
                },
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }

  // Helper because SettingsModel fields are final and we don't have copyWith yet in the PODO? 
  // Wait, I didn't add copyWith to SettingsModel in the refactor step. I should check.
  // Refactoring step for settings_model.dart didn't explicitly add copyWith.
  // I will assume I need to construct it manually or update the model. 
  // For safety, I'll construct it manually here using the public fields.
  SettingsModel _copySettings(SettingsModel s, {
    bool? isDarkMode,
    bool? reduceMotion,
    bool? enableHaptics,
    bool? enableSounds,
    bool? enableConfetti,
    String? defaultTheme,
  }) {
    return SettingsModel(
      id: s.id,
      isDarkMode: isDarkMode ?? s.isDarkMode,
      reduceMotion: reduceMotion ?? s.reduceMotion,
      enableHaptics: enableHaptics ?? s.enableHaptics,
      enableSounds: enableSounds ?? s.enableSounds,
      enableConfetti: enableConfetti ?? s.enableConfetti,
      defaultTheme: defaultTheme ?? s.defaultTheme,
      hasSeenOnboarding: s.hasSeenOnboarding, // Preserve this field
    );
  }
}
