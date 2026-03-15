class SettingsModel {
  final int? id;
  final bool isDarkMode;
  final bool reduceMotion;
  final bool enableHaptics;
  final bool enableSounds;
  final bool enableConfetti;
  final String defaultTheme;
  final bool hasSeenOnboarding;

  SettingsModel({
    this.id,
    this.isDarkMode = false,
    this.reduceMotion = false,
    this.enableHaptics = true,
    this.enableSounds = true,
    this.enableConfetti = true,
    this.defaultTheme = 'system',
    this.hasSeenOnboarding = false,
  });

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'isDarkMode': isDarkMode ? 1 : 0,
      'reduceMotion': reduceMotion ? 1 : 0,
      'enableHaptics': enableHaptics ? 1 : 0,
      'enableSounds': enableSounds ? 1 : 0,
      'enableConfetti': enableConfetti ? 1 : 0,
      'defaultTheme': defaultTheme,
      'hasSeenOnboarding': hasSeenOnboarding ? 1 : 0,
    };
    
    // Only include id if it's not null
    if (id != null) {
      map['id'] = id;
    }
    
    return map;
  }

  factory SettingsModel.fromMap(Map<String, dynamic> map) {
    return SettingsModel(
      id: map['id'],
      isDarkMode: map['isDarkMode'] == 1,
      reduceMotion: map['reduceMotion'] == 1,
      enableHaptics: map['enableHaptics'] == 1,
      enableSounds: map['enableSounds'] == 1,
      enableConfetti: map['enableConfetti'] == 1,
      defaultTheme: map['defaultTheme'] ?? 'system',
      hasSeenOnboarding: map['hasSeenOnboarding'] == 1,
    );
  }
}
