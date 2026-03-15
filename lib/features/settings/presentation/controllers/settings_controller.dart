import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/repository_providers.dart';
import '../../data/models/settings_model.dart';

final settingsProvider = StateNotifierProvider<SettingsController, AsyncValue<SettingsModel>>((ref) {
  return SettingsController(ref);
});

class SettingsController extends StateNotifier<AsyncValue<SettingsModel>> {
  final Ref _ref;

  SettingsController(this._ref) : super(const AsyncValue.loading()) {
    loadSettings();
  }

  Future<void> loadSettings() async {
    state = const AsyncValue.loading();
    try {
      final repository = _ref.read(settingsRepositoryProvider);
      final settings = await repository.getSettings();
      state = AsyncValue.data(settings);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> toggleDarkMode(bool isDark) async {
    await _updateSettings((s) => SettingsModel(
      id: s.id,
      isDarkMode: isDark,
      reduceMotion: s.reduceMotion,
      enableHaptics: s.enableHaptics,
      enableSounds: s.enableSounds,
      enableConfetti: s.enableConfetti,
      defaultTheme: s.defaultTheme,
    ));
  }

  Future<void> updateSettings(SettingsModel newSettings) async {
    try {
      final repository = _ref.read(settingsRepositoryProvider);
      await repository.saveSettings(newSettings);
      state = AsyncValue.data(newSettings);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> completeOnboarding() async {
    state.whenData((settings) async {
      final newSettings = SettingsModel(
        id: settings.id,
        isDarkMode: settings.isDarkMode,
        reduceMotion: settings.reduceMotion,
        enableHaptics: settings.enableHaptics,
        enableSounds: settings.enableSounds,
        enableConfetti: settings.enableConfetti,
        defaultTheme: settings.defaultTheme,
        hasSeenOnboarding: true,
      );
      await updateSettings(newSettings);
    });
  }

  Future<void> _updateSettings(SettingsModel Function(SettingsModel) updater) async {
    state.whenData((currentSettings) async {
      final newSettings = updater(currentSettings);
      await updateSettings(newSettings);
    });
  }
}
