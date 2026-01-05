import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_overlay_window/flutter_overlay_window.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_settings.dart';
import '../services/settings_repository.dart';

class OverlayTimerApp extends StatelessWidget {
  const OverlayTimerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: OverlayTimerScreen(),
    );
  }
}

class OverlayTimerScreen extends StatefulWidget {
  const OverlayTimerScreen({super.key});

  @override
  State<OverlayTimerScreen> createState() => _OverlayTimerScreenState();
}

class _OverlayTimerScreenState extends State<OverlayTimerScreen> {
  static const _screenEventKey = 'screenEvent';
  static const _screenEventCounterKey = 'screenEventCounter';
  static const _totalSecondsKey = 'totalSeconds';
  static const _totalResetDayKey = 'totalResetDay';

  static const _eventScreenOff = 'screen_off';
  static const _eventScreenOn = 'screen_on';
  static const _eventUserPresent = 'user_present';

  AppSettings? _settings;
  SharedPreferences? _prefs;
  final AudioPlayer _audioPlayer = AudioPlayer();
  StreamSubscription<dynamic>? _overlaySubscription;
  Timer? _ticker;
  bool _isPolling = false;
  bool _screenActive = true;
  int _lastEventCounter = 0;
  int _elapsedSeconds = 0;
  int _totalSeconds = 0;
  String? _totalResetDay;
  bool _isRunning = true;

  @override
  void initState() {
    super.initState();
    _loadInitialSettings();
    _overlaySubscription = FlutterOverlayWindow.overlayListener.listen(
      _handleOverlayEvent,
    );
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _overlaySubscription?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _loadInitialSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _prefs = prefs;
    final repo = SettingsRepository(prefs);
    final settings = repo.load();
    _totalSeconds = prefs.getInt(_totalSecondsKey) ?? 0;
    _totalResetDay = prefs.getString(_totalResetDayKey);
    _lastEventCounter = prefs.getInt(_screenEventCounterKey) ?? 0;
    final lastEvent = prefs.getString(_screenEventKey);
    if (!mounted) {
      return;
    }
    setState(() {
      _settings = settings;
      _isRunning = true;
    });
    _maybeResetTotal(force: true);
    if (lastEvent != null) {
      _applyScreenEvent(lastEvent, initial: true);
    }
    _startTicker();
  }

  void _handleOverlayEvent(dynamic event) {
    if (event is! Map) {
      return;
    }
    final data = Map<String, dynamic>.from(event as Map);
    final settings = AppSettings.fromMap(data);
    setState(() {
      _settings = settings;
      if (!settings.allowPauseReset) {
        _isRunning = _screenActive;
      }
    });
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || !_isRunning) {
        _pollScreenEvent();
        return;
      }
      _pollScreenEvent();
      setState(() {
        _elapsedSeconds += 1;
      });
      _maybeResetTotal(force: false);
      _maybePlayAlert();
    });
  }

  Future<void> _maybePlayAlert() async {
    final settings = _settings;
    if (settings == null || !settings.soundEnabled) {
      return;
    }
    final intervalSeconds = settings.intervalMinutes * 60;
    if (intervalSeconds <= 0 || _elapsedSeconds == 0) {
      return;
    }
    if (_elapsedSeconds % intervalSeconds != 0) {
      return;
    }
    final count = _elapsedSeconds ~/ intervalSeconds;
    for (var i = 0; i < count; i++) {
      await _audioPlayer.play(AssetSource('sounds/alert.wav'), volume: 1.0);
      if (i < count - 1) {
        await Future<void>.delayed(const Duration(milliseconds: 300));
      }
    }
  }

  void _pollScreenEvent() {
    if (_isPolling || _prefs == null) {
      return;
    }
    _isPolling = true;
    _refreshScreenEvent().whenComplete(() {
      _isPolling = false;
    });
  }

  Future<void> _refreshScreenEvent() async {
    final prefs = _prefs;
    if (prefs == null) {
      return;
    }
    await prefs.reload();
    final counter = prefs.getInt(_screenEventCounterKey) ?? 0;
    if (counter == _lastEventCounter) {
      return;
    }
    _lastEventCounter = counter;
    final event = prefs.getString(_screenEventKey);
    if (event == null) {
      return;
    }
    _applyScreenEvent(event);
  }

  void _applyScreenEvent(String event, {bool initial = false}) {
    final settings = _settings;
    if (event == _eventScreenOff) {
      if (initial) {
        _screenActive = false;
        _isRunning = false;
        _elapsedSeconds = 0;
        return;
      }
      _handleScreenInactive();
      return;
    }
    if (event == _eventScreenOn) {
      if (settings?.startMode == TimerStartMode.screenOn) {
        _handleScreenActive(initial: initial);
      } else if (initial) {
        _screenActive = false;
        _isRunning = false;
        _elapsedSeconds = 0;
      }
      return;
    }
    if (event == _eventUserPresent) {
      if (settings?.startMode == TimerStartMode.deviceUnlock) {
        _handleScreenActive(initial: initial);
      }
    }
  }

  void _handleScreenInactive() {
    if (!_screenActive && _elapsedSeconds == 0) {
      return;
    }
    setState(() {
      _screenActive = false;
      _isRunning = false;
      if (_elapsedSeconds > 0) {
        _totalSeconds += _elapsedSeconds;
        _elapsedSeconds = 0;
      }
    });
    _saveTotalSeconds();
  }

  void _handleScreenActive({required bool initial}) {
    if (_screenActive && !initial) {
      return;
    }
    setState(() {
      _screenActive = true;
      _elapsedSeconds = 0;
      _isRunning = true;
    });
  }

  Future<void> _saveTotalSeconds() async {
    final prefs = _prefs;
    if (prefs == null) {
      return;
    }
    await prefs.setInt(_totalSecondsKey, _totalSeconds);
  }

  void _maybeResetTotal({required bool force}) {
    final settings = _settings;
    if (settings == null || _prefs == null) {
      return;
    }
    final now = DateTime.now();
    final resetDay = _resetDayFor(
      now,
      settings.resetHour,
      settings.resetMinute,
    );
    final resetDayKey = _formatDayKey(resetDay);
    if (!force && resetDayKey == _totalResetDay) {
      return;
    }
    if (resetDayKey != _totalResetDay) {
      setState(() {
        _totalSeconds = 0;
        _totalResetDay = resetDayKey;
      });
      _saveTotalSeconds();
      _prefs!.setString(_totalResetDayKey, resetDayKey);
    }
  }

  void _togglePause() {
    setState(() {
      _isRunning = !_isRunning;
    });
  }

  void _resetTimer() {
    setState(() {
      _elapsedSeconds = 0;
      _isRunning = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final settings = _settings;
    final timeLabel = _formatElapsed(_elapsedSeconds);
    final totalLabel = _formatElapsed(_totalSeconds + _elapsedSeconds);
    final scale = _overlayScale(settings?.overlayScale);
    final textScale = _textScale(settings?.overlayTextScale);

    return Material(
      color: Colors.transparent,
      child: Align(
        alignment: Alignment.center,
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: 12 * scale,
            vertical: 8 * scale,
          ),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.75),
            borderRadius: BorderRadius.circular(14 * scale),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$timeLabel | $totalLabel',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24 * textScale,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (settings?.allowPauseReset == true) ...[
                  SizedBox(height: 6 * scale),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: _togglePause,
                        icon: Icon(
                          _isRunning ? Icons.pause : Icons.play_arrow,
                          color: Colors.white,
                          size: 18 * textScale,
                        ),
                        tooltip: _isRunning ? 'Pause' : 'Resume',
                      ),
                      IconButton(
                        onPressed: _resetTimer,
                        icon: Icon(
                          Icons.restart_alt,
                          color: Colors.white,
                          size: 18 * textScale,
                        ),
                        tooltip: 'Reset',
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatElapsed(int totalSeconds) {
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    if (hours > 0) {
      return '${_two(hours)}:${_two(minutes)}:${_two(seconds)}';
    }
    return '${_two(minutes)}:${_two(seconds)}';
  }

  String _two(int value) => value.toString().padLeft(2, '0');

  DateTime _resetDayFor(DateTime now, int hour, int minute) {
    final resetToday = DateTime(now.year, now.month, now.day, hour, minute);
    if (now.isBefore(resetToday)) {
      final previous = now.subtract(const Duration(days: 1));
      return DateTime(previous.year, previous.month, previous.day);
    }
    return DateTime(now.year, now.month, now.day);
  }

  String _formatDayKey(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  double _overlayScale(double? scale) {
    if (scale == null || scale <= 0) {
      return 1.0;
    }
    return scale.clamp(0.5, 3.0);
  }

  double _textScale(double? scale) {
    if (scale == null || scale <= 0) {
      return 1.0;
    }
    return scale.clamp(0.5, 3.5);
  }
}
