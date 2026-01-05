import 'package:flutter_overlay_window/flutter_overlay_window.dart';
import 'package:flutter/services.dart';

import '../models/app_settings.dart';

class OverlayService {
  static const MethodChannel _screenChannel = MethodChannel(
    'floating_timer/screen_monitor',
  );

  Future<bool> ensurePermission() async {
    final hasPermission = await FlutterOverlayWindow.isPermissionGranted();
    if (hasPermission) {
      return true;
    }
    return await FlutterOverlayWindow.requestPermission() ?? false;
  }

  Future<void> showOverlay(AppSettings settings) async {
    final size = _sizeFor(settings.overlayScale);
    await FlutterOverlayWindow.showOverlay(
      height: size.height,
      width: size.width,
      alignment: OverlayAlignment.center,
      flag: OverlayFlag.defaultFlag,
      enableDrag: true,
      overlayTitle: '',
      overlayContent: '',
      positionGravity: PositionGravity.none,
    );
    await syncSettings(settings);
  }

  Future<bool> isOverlayActive() async {
    return FlutterOverlayWindow.isActive();
  }

  Future<void> closeOverlay() async {
    await FlutterOverlayWindow.closeOverlay();
  }

  Future<void> syncSettings(AppSettings settings) async {
    await FlutterOverlayWindow.shareData(settings.toMap());
  }

  Future<void> resizeOverlay(AppSettings settings) async {
    final size = _sizeFor(settings.overlayScale);
    try {
      await FlutterOverlayWindow.resizeOverlay(size.width, size.height, true);
    } on MissingPluginException {
      await FlutterOverlayWindow.closeOverlay();
      await FlutterOverlayWindow.showOverlay(
        height: size.height,
        width: size.width,
        alignment: OverlayAlignment.center,
        flag: OverlayFlag.defaultFlag,
        enableDrag: true,
        overlayTitle: '',
        overlayContent: '',
        positionGravity: PositionGravity.none,
      );
      await syncSettings(settings);
    }
  }

  Future<void> startScreenMonitor() async {
    await _screenChannel.invokeMethod('start');
  }

  Future<void> stopScreenMonitor() async {
    await _screenChannel.invokeMethod('stop');
  }

  OverlayDimensions _sizeFor(double scale) {
    final clamped = scale.clamp(0.5, 3.0);
    return OverlayDimensions(
      width: (200 * clamped).round(),
      height: (160 * clamped).round(),
    );
  }
}

class OverlayDimensions {
  const OverlayDimensions({required this.width, required this.height});

  final int width;
  final int height;
}
