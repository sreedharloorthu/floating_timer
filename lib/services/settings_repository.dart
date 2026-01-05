import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_settings.dart';

class SettingsRepository {
  SettingsRepository(this._prefs);

  static const _enabledKey = 'enabled';
  static const _startModeKey = 'startMode';
  static const _pauseResetModeKey = 'pauseResetMode';
  static const _soundEnabledKey = 'soundEnabled';
  static const _intervalMinutesKey = 'intervalMinutes';
  static const _autoStartOnBootKey = 'autoStartOnBoot';
  static const _overlayScaleKey = 'overlayScale';
  static const _overlayTextScaleKey = 'overlayTextScale';
  static const _resetHourKey = 'resetHour';
  static const _resetMinuteKey = 'resetMinute';

  final SharedPreferences _prefs;

  AppSettings load() {
    return AppSettings(
      enabled: _prefs.getBool(_enabledKey) ?? false,
      startMode:
          TimerStartMode.values[_prefs.getInt(_startModeKey) ??
              TimerStartMode.screenOn.index],
      pauseResetMode:
          PauseResetMode.values[_prefs.getInt(_pauseResetModeKey) ??
              PauseResetMode.disabled.index],
      soundEnabled: _prefs.getBool(_soundEnabledKey) ?? true,
      intervalMinutes:
          _prefs.getInt(_intervalMinutesKey) ??
          AppSettings.defaultIntervalMinutes,
      autoStartOnBoot: _prefs.getBool(_autoStartOnBootKey) ?? false,
      overlayScale: _prefs.getDouble(_overlayScaleKey) ?? 1.0,
      overlayTextScale: _prefs.getDouble(_overlayTextScaleKey) ?? 1.0,
      resetHour: _prefs.getInt(_resetHourKey) ?? 0,
      resetMinute: _prefs.getInt(_resetMinuteKey) ?? 0,
    );
  }

  Future<void> save(AppSettings settings) async {
    await _prefs.setBool(_enabledKey, settings.enabled);
    await _prefs.setInt(_startModeKey, settings.startMode.index);
    await _prefs.setInt(_pauseResetModeKey, settings.pauseResetMode.index);
    await _prefs.setBool(_soundEnabledKey, settings.soundEnabled);
    await _prefs.setInt(_intervalMinutesKey, settings.intervalMinutes);
    await _prefs.setBool(_autoStartOnBootKey, settings.autoStartOnBoot);
    await _prefs.setDouble(_overlayScaleKey, settings.overlayScale);
    await _prefs.setDouble(_overlayTextScaleKey, settings.overlayTextScale);
    await _prefs.setInt(_resetHourKey, settings.resetHour);
    await _prefs.setInt(_resetMinuteKey, settings.resetMinute);
  }
}
