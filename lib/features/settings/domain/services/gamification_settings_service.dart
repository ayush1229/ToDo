import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/settings_model.dart';
import '../data/repositories/settings_repository.dart';
import '../../../../core/services/repository_providers.dart';

/// Provider for accessing settings throughout the app
final settingsStreamProvider = StreamProvider<SettingsModel>((ref) {
  final repository = ref.watch(settingsRepositoryProvider);
  return repository.watchSettings();
});

/// Singleton provider for gamification settings
/// This allows GamificationResultWidget and other components to check settings
final gamificationSettingsProvider = Provider<GamificationSettingsService>((ref) {
  return GamificationSettingsService(ref);
});

/// Service to check gamification settings
class GamificationSettings Service {
  final Ref _ref;

  GamificationSettingsService(this._ref);

  /// Check if haptics are enabled
  bool get isHapticsEnabled {
    final settingsAsync = _ref.read(settingsProvider);
    return settingsAsync.when(
      data: (settings) => settings.enableHaptics,
      loading: () => true, // Default enabled
      error: (_, __) => true,
    );
  }

  /// Check if sounds are enabled
  bool get isSoundsEnabled {
    final settingsAsync = _ref.read(settingsProvider);
    return settingsAsync.when(
      data: (settings) => settings.enableSounds,
      loading: () => true,
      error: (_, __) => true,
    );
  }

  /// Check if confetti is enabled
  bool get isConfettiEnabled {
    final settingsAsync = _ref.read(settingsProvider);
    return settingsAsync.when(
      data: (settings) => settings.enableConfetti,
      loading: () => true,
      error: (_, __) => true,
    );
  }

  /// Check if motion should be reduced
  bool get shouldReduceMotion {
    final settingsAsync = _ref.read(settingsProvider);
    return settingsAsync.when(
      data: (settings) => settings.reduceMotion,
      loading: () => false, // Default not reduced
      error: (_, __) => false,
    );
  }
}
