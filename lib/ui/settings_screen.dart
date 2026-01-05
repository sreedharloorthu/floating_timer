import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../models/app_settings.dart';
import '../services/overlay_service.dart';
import '../services/settings_controller.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.controller,
    required this.overlayService,
  });

  final SettingsController controller;
  final OverlayService overlayService;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _customIntervalController;
  late int _selectedIntervalPreset;
  late TextEditingController _overlayScaleController;
  late TextEditingController _textScaleController;

  AppSettings get _settings => widget.controller.settings;

  @override
  void initState() {
    super.initState();
    _selectedIntervalPreset = _presetForMinutes(_settings.intervalMinutes);
    _customIntervalController = TextEditingController(
      text: _settings.intervalMinutes.toString(),
    );
    _overlayScaleController = TextEditingController(
      text: _settings.overlayScale.toStringAsFixed(2),
    );
    _textScaleController = TextEditingController(
      text: _settings.overlayTextScale.toStringAsFixed(2),
    );
    widget.controller.addListener(_onSettingsChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncOverlayWithSettings();
    });
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onSettingsChanged);
    _customIntervalController.dispose();
    _overlayScaleController.dispose();
    _textScaleController.dispose();
    super.dispose();
  }

  void _onSettingsChanged() {
    final intervalPreset = _presetForMinutes(_settings.intervalMinutes);
    setState(() {
      _selectedIntervalPreset = intervalPreset;
      if (intervalPreset == -1) {
        _customIntervalController.text = _settings.intervalMinutes.toString();
      }
      _overlayScaleController.text = _settings.overlayScale.toStringAsFixed(2);
      _textScaleController.text = _settings.overlayTextScale.toStringAsFixed(2);
    });
  }

  Future<void> _syncOverlayWithSettings() async {
    if (!_settings.enabled) {
      return;
    }
    await widget.overlayService.startScreenMonitor();
    final isActive = await widget.overlayService.isOverlayActive();
    if (isActive) {
      await widget.overlayService.syncSettings(_settings);
      return;
    }
    final granted = await widget.overlayService.ensurePermission();
    if (granted) {
      await widget.overlayService.showOverlay(_settings);
    }
  }

  int _presetForMinutes(int minutes) {
    if (minutes == 5 || minutes == 10 || minutes == 15) {
      return minutes;
    }
    return -1;
  }

  Future<void> _applySettings(AppSettings settings) async {
    final previous = widget.controller.settings;
    await widget.controller.update(settings);
    await widget.overlayService.syncSettings(settings);
    if (settings.enabled && previous.overlayScale != settings.overlayScale) {
      final isActive = await widget.overlayService.isOverlayActive();
      if (isActive) {
        await widget.overlayService.resizeOverlay(settings);
      }
    }
    if (settings.enabled) {
      await widget.overlayService.startScreenMonitor();
    }
  }

  Future<void> _toggleEnabled(bool enabled) async {
    final updated = _settings.copyWith(enabled: enabled);
    await _applySettings(updated);
    if (enabled) {
      final granted = await widget.overlayService.ensurePermission();
      if (!granted) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Overlay permission is required.')),
          );
        }
        return;
      }
      await widget.overlayService.showOverlay(updated);
    } else {
      await widget.overlayService.closeOverlay();
      await widget.overlayService.stopScreenMonitor();
    }
  }

  Future<void> _setIntervalPreset(int minutes) async {
    setState(() {
      _selectedIntervalPreset = minutes;
    });
    await _applySettings(_settings.copyWith(intervalMinutes: minutes));
  }

  Future<void> _applyCustomInterval() async {
    final raw = _customIntervalController.text.trim();
    final minutes = int.tryParse(raw);
    if (minutes == null || minutes <= 0) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Enter a valid interval in minutes.')),
        );
      }
      return;
    }
    setState(() {
      _selectedIntervalPreset = -1;
    });
    await _applySettings(_settings.copyWith(intervalMinutes: minutes));
  }

  Future<void> _applyOverlayScale() async {
    final raw = _overlayScaleController.text.trim();
    final scale = double.tryParse(raw);
    if (scale == null || scale <= 0) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Enter a valid overlay scale.')),
        );
      }
      return;
    }
    await _applySettings(_settings.copyWith(overlayScale: scale));
  }

  Future<void> _applyTextScale() async {
    final raw = _textScaleController.text.trim();
    final scale = double.tryParse(raw);
    if (scale == null || scale <= 0) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Enter a valid text scale.')),
        );
      }
      return;
    }
    await _applySettings(_settings.copyWith(overlayTextScale: scale));
  }

  Future<void> _pickResetTime() async {
    final initialTime = TimeOfDay(
      hour: _settings.resetHour,
      minute: _settings.resetMinute,
    );
    final picked = await showTimePicker(
      context: context,
      initialTime: initialTime,
    );
    if (picked == null) {
      return;
    }
    await _applySettings(
      _settings.copyWith(resetHour: picked.hour, resetMinute: picked.minute),
    );
  }

  Future<void> _requestOverlayPermission() async {
    final granted = await widget.overlayService.ensurePermission();
    if (!granted && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Overlay permission not granted.')),
      );
    }
  }

  Future<void> _requestBatteryOptimizationIgnore() async {
    final status = await Permission.ignoreBatteryOptimizations.request();
    if (status.isDenied && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Battery optimization permission denied.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = _settings;

    return Scaffold(
      appBar: AppBar(title: const Text('Floating Timer')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SwitchListTile(
              title: const Text('Enable floating timer'),
              subtitle: const Text('Show timer overlay during screen use'),
              value: settings.enabled,
              onChanged: _toggleEnabled,
            ),
            const SizedBox(height: 12),
            ListTile(
              title: const Text('Start condition'),
              subtitle: const Text('Pick when the timer should start'),
              trailing: DropdownButton<TimerStartMode>(
                value: settings.startMode,
                onChanged: (value) {
                  if (value == null) return;
                  _applySettings(settings.copyWith(startMode: value));
                },
                items: const [
                  DropdownMenuItem(
                    value: TimerStartMode.screenOn,
                    child: Text('Screen on'),
                  ),
                  DropdownMenuItem(
                    value: TimerStartMode.deviceUnlock,
                    child: Text('Device unlocked'),
                  ),
                ],
              ),
            ),
            ListTile(
              title: const Text('Pause/reset controls'),
              subtitle: const Text('Allow pausing or resetting the timer'),
              trailing: DropdownButton<PauseResetMode>(
                value: settings.pauseResetMode,
                onChanged: (value) {
                  if (value == null) return;
                  _applySettings(settings.copyWith(pauseResetMode: value));
                },
                items: const [
                  DropdownMenuItem(
                    value: PauseResetMode.disabled,
                    child: Text('No pause/reset'),
                  ),
                  DropdownMenuItem(
                    value: PauseResetMode.enabled,
                    child: Text('Pause/reset'),
                  ),
                ],
              ),
            ),
            const Text(
              'Overlay size scale',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _overlayScaleController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Scale (e.g. 1.0, 1.5, 2.0)',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: _applyOverlayScale,
                  child: const Text('Apply'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              'Timer text scale',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _textScaleController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Scale (e.g. 1.0, 1.4, 1.8)',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: _applyTextScale,
                  child: const Text('Apply'),
                ),
              ],
            ),
            const Divider(height: 24),
            SwitchListTile(
              title: const Text('Sound alerts'),
              subtitle: const Text('Play a short alert sound at each interval'),
              value: settings.soundEnabled,
              onChanged: (value) =>
                  _applySettings(settings.copyWith(soundEnabled: value)),
            ),
            const SizedBox(height: 8),
            const Text(
              'Alert interval',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            RadioListTile<int>(
              value: 5,
              groupValue: _selectedIntervalPreset,
              title: const Text('Every 5 minutes'),
              onChanged: (value) {
                if (value == null) return;
                _setIntervalPreset(value);
              },
            ),
            RadioListTile<int>(
              value: 10,
              groupValue: _selectedIntervalPreset,
              title: const Text('Every 10 minutes'),
              onChanged: (value) {
                if (value == null) return;
                _setIntervalPreset(value);
              },
            ),
            RadioListTile<int>(
              value: 15,
              groupValue: _selectedIntervalPreset,
              title: const Text('Every 15 minutes'),
              onChanged: (value) {
                if (value == null) return;
                _setIntervalPreset(value);
              },
            ),
            RadioListTile<int>(
              value: -1,
              groupValue: _selectedIntervalPreset,
              title: const Text('Custom interval'),
              onChanged: (value) {
                if (value == null) return;
                setState(() {
                  _selectedIntervalPreset = value;
                });
              },
            ),
            if (_selectedIntervalPreset == -1)
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _customIntervalController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Minutes',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: _applyCustomInterval,
                    child: const Text('Apply'),
                  ),
                ],
              ),
            const Divider(height: 24),
            SwitchListTile(
              title: const Text('Start on boot'),
              subtitle: const Text('Auto-start overlay after reboot'),
              value: settings.autoStartOnBoot,
              onChanged: (value) =>
                  _applySettings(settings.copyWith(autoStartOnBoot: value)),
            ),
            ListTile(
              title: const Text('Daily reset time'),
              subtitle: const Text('Reset total timer at this time'),
              trailing: TextButton(
                onPressed: _pickResetTime,
                child: Text(
                  _formatTime(settings.resetHour, settings.resetMinute),
                ),
              ),
            ),
            const Divider(height: 24),
            const Text(
              'Permissions',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _requestOverlayPermission,
              child: const Text('Grant overlay permission'),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _requestBatteryOptimizationIgnore,
              child: const Text('Ignore battery optimizations'),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () => openAppSettings(),
              child: const Text('Open app settings'),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(int hour, int minute) {
    final time = TimeOfDay(hour: hour, minute: minute);
    return time.format(context);
  }
}
