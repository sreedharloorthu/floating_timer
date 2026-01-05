# Floating Timer Android App Requirements Document (Updated)

## 1. Purpose and Goals
The app helps users become aware of their phone usage time by showing a
floating timer overlay during active screen use. The overlay stays above other
apps and provides periodic, configurable sound alerts to gently remind users
about elapsed screen time. A daily total is tracked and resets at a user-
selected time.

Primary goals:
- Provide a minimal, always-available timer overlay without interrupting the
  user’s current activity.
- Offer flexible start/stop behavior based on screen state.
- Provide configurable alert intervals and progressive alert cadence.
- Track daily totals that reset at a predictable, user-defined time.

## 2. Target Platform and Constraints
- Platform: Android
- Minimum Android version: 8.0 (API 26+)
- Framework: Flutter
- Foreground service required for reliable screen state monitoring.

## 3. Scope
Included:
- Floating timer overlay with drag, size scale, and text scale.
- Screen state tracking (screen on/off, device unlocked).
- Sound alerts at intervals with progressive counts.
- Daily total time tracking and reset.
- Settings screen for configuration.

Excluded (future enhancements):
- Detailed analytics or reporting dashboards.
- Cloud sync or multi-device support.
- iOS implementation.

## 4. Functional Requirements

### 4.1 Floating Timer Overlay
The app must display a small floating widget above all other apps:
- The overlay is draggable and can be repositioned anywhere on screen.
- The overlay shows two time values:
  - Current session time (since last screen start).
  - Daily total time (sum of session times since last reset).
- Display format:
  - Default: `MM:SS | MM:SS`.
  - If any time exceeds 1 hour, format as `HH:MM:SS`.
- Overlay sizing:
  - Overlay size is controlled by a numeric scale input (e.g., 1.0, 1.5, 2.0).
  - Text size is controlled by a separate numeric scale input.
  - Scaling must update the overlay without restarting the app.

### 4.2 Timer Start Conditions
- The timer starts automatically based on user preference:
  - Screen ON, or
  - Device unlocked (USER_PRESENT).
- When the selected start condition is satisfied, the session timer starts at 0.

### 4.3 Timer Stop and Reset Behavior
- When the screen turns OFF:
  - The current session time stops and resets to 0.
  - The session time is added to the daily total.
- If the start mode is "Device unlocked", the session remains stopped until
  the device is unlocked again.

### 4.4 Daily Total Time
- Daily total aggregates all session time since the last reset.
- Daily reset time is configurable by the user:
  - Default reset time: 12:00 AM (local device time).
  - Reset occurs once per day when the configured time is crossed.
- Reset rules:
  - When the reset time is reached, total time resets to 0.
  - The current session time is unaffected and continues as normal.

### 4.5 Alert and Notification Behavior
- Interval alerts are audible and optional.
- Supported interval values:
  - 5 minutes
  - 10 minutes
  - 15 minutes
  - Custom interval in minutes
- Progressive alert count:
  - First interval: play sound 1 time.
  - Second interval: play sound 2 times.
  - Nth interval: play sound N times.
- Alerts must only occur when the screen is active and the session timer is
  running.

### 4.6 Settings Screen
The settings screen must provide the following options:
- Enable/disable the floating timer overlay.
- Start mode:
  - Screen ON
  - Device unlocked
- Pause/reset controls:
  - Enabled or disabled.
  - If enabled, pause and reset buttons appear on the overlay.
- Interval selection:
  - 5/10/15 minutes or custom value.
- Sound alerts:
  - Toggle on/off.
- Daily reset time:
  - Time picker to select reset hour/minute.
- Overlay size scale:
  - Numeric entry (floating point).
- Text size scale:
  - Numeric entry (floating point).
- Start on boot:
  - Toggle to resume overlay after device reboot.

### 4.7 Permissions and System Integration
- The app must request and handle:
  - Draw over other apps (SYSTEM_ALERT_WINDOW).
  - Foreground service permission.
  - Receive boot completed (if auto-start is enabled).
  - Ignore battery optimizations (recommended).
- If permission is denied, the app must explain why it is required and provide
  a direct link to system settings.

### 4.8 Screen Monitoring
- A foreground service must monitor screen events:
  - SCREEN_ON
  - SCREEN_OFF
  - USER_PRESENT
- The overlay must respond to these events even if the main app is not visible.
- A persistent notification must be shown when monitoring is active.

## 5. Non-Functional Requirements

### 5.1 Performance
- Timer updates at 1-second intervals.
- CPU and memory usage should remain minimal.

### 5.2 Battery
- Use foreground service only when necessary.
- Avoid polling or background work beyond screen event monitoring.

### 5.3 Reliability
- App should not crash if permissions are revoked.
- Overlay should recover after app restart or device reboot.

## 6. UI/UX Guidelines
- Overlay should be non-intrusive, compact, and readable.
- Text and size controls should provide meaningful, noticeable changes.
- Settings layout should remain simple and easy to scan.

## 7. Deliverables
- Android APK / App Bundle.
- Source code.
- Updated README with usage instructions.
- Permissions usage explanation.

## 8. Assumptions and Notes
- Daily reset uses device local time.
- Overlay resizing may recreate the overlay on some devices.
- The foreground service notification is required by Android policy.
