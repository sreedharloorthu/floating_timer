# Floating Timer

Floating Timer is an Android app that displays a draggable timer overlay while
the screen is active. It alerts you at configurable intervals to help you stay
aware of screen time.

## Features

- Floating overlay timer with drag support
- Current session time and daily total time displayed as `MM:SS | MM:SS`
- Start mode: screen on or device unlock
- Interval alerts with progressive beeps (1x at first interval, 2x at second)
- Daily total reset time (default 12:00 AM)
- Customizable overlay size and text size
- Optional pause/reset controls
- Sound alerts toggle

## Permissions

- Draw over other apps
- Foreground service (screen monitoring)
- Ignore battery optimizations (recommended)
- Receive boot completed (if auto-start on boot is enabled)

## Setup

1) Install Flutter and Android SDK.
2) Fetch dependencies:
   `flutter pub get`
3) Run on a device/emulator:
   `flutter run`

## Build APK

`flutter build apk`

APK output:
`build/app/outputs/flutter-apk/app-release.apk`

## Usage

1) Open the app and grant overlay permission.
2) Enable the floating timer.
3) Configure interval, start mode, alert sound, and reset time as needed.

## Notes

- The overlay uses a foreground service to monitor screen state.
- Size changes may recreate the overlay on some devices.
