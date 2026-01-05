enum TimerStartMode { screenOn, deviceUnlock }

enum PauseResetMode { disabled, enabled }

class AppSettings {
  const AppSettings({
    required this.enabled,
    required this.startMode,
    required this.pauseResetMode,
    required this.soundEnabled,
    required this.intervalMinutes,
    required this.autoStartOnBoot,
    required this.overlayScale,
    required this.overlayTextScale,
    required this.resetHour,
    required this.resetMinute,
  });

  final bool enabled;
  final TimerStartMode startMode;
  final PauseResetMode pauseResetMode;
  final bool soundEnabled;
  final int intervalMinutes;
  final bool autoStartOnBoot;
  final double overlayScale;
  final double overlayTextScale;
  final int resetHour;
  final int resetMinute;

  static const int defaultIntervalMinutes = 5;

  bool get allowPauseReset => pauseResetMode == PauseResetMode.enabled;

  AppSettings copyWith({
    bool? enabled,
    TimerStartMode? startMode,
    PauseResetMode? pauseResetMode,
    bool? soundEnabled,
    int? intervalMinutes,
    bool? autoStartOnBoot,
    double? overlayScale,
    double? overlayTextScale,
    int? resetHour,
    int? resetMinute,
  }) {
    return AppSettings(
      enabled: enabled ?? this.enabled,
      startMode: startMode ?? this.startMode,
      pauseResetMode: pauseResetMode ?? this.pauseResetMode,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      intervalMinutes: intervalMinutes ?? this.intervalMinutes,
      autoStartOnBoot: autoStartOnBoot ?? this.autoStartOnBoot,
      overlayScale: overlayScale ?? this.overlayScale,
      overlayTextScale: overlayTextScale ?? this.overlayTextScale,
      resetHour: resetHour ?? this.resetHour,
      resetMinute: resetMinute ?? this.resetMinute,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'enabled': enabled,
      'startMode': startMode.index,
      'pauseResetMode': pauseResetMode.index,
      'soundEnabled': soundEnabled,
      'intervalMinutes': intervalMinutes,
      'autoStartOnBoot': autoStartOnBoot,
      'overlayScale': overlayScale,
      'overlayTextScale': overlayTextScale,
      'resetHour': resetHour,
      'resetMinute': resetMinute,
    };
  }

  static AppSettings fromMap(Map<String, dynamic> map) {
    return AppSettings(
      enabled: map['enabled'] == true,
      startMode: TimerStartMode.values[(map['startMode'] ?? 0) as int],
      pauseResetMode:
          PauseResetMode.values[(map['pauseResetMode'] ?? 0) as int],
      soundEnabled: map['soundEnabled'] == true,
      intervalMinutes:
          (map['intervalMinutes'] as int?) ?? defaultIntervalMinutes,
      autoStartOnBoot: map['autoStartOnBoot'] == true,
      overlayScale: _toDouble(map['overlayScale']) ?? 1.0,
      overlayTextScale: _toDouble(map['overlayTextScale']) ?? 1.0,
      resetHour: (map['resetHour'] as int?) ?? 0,
      resetMinute: (map['resetMinute'] as int?) ?? 0,
    );
  }

  static double? _toDouble(Object? value) {
    if (value is double) {
      return value;
    }
    if (value is int) {
      return value.toDouble();
    }
    if (value is String) {
      return double.tryParse(value);
    }
    return null;
  }
}
