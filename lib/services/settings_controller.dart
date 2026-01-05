import 'package:flutter/foundation.dart';

import '../models/app_settings.dart';
import 'settings_repository.dart';

class SettingsController extends ChangeNotifier {
  SettingsController(this._repository, this._settings);

  final SettingsRepository _repository;
  AppSettings _settings;

  AppSettings get settings => _settings;

  Future<void> update(AppSettings settings) async {
    _settings = settings;
    await _repository.save(_settings);
    notifyListeners();
  }
}
