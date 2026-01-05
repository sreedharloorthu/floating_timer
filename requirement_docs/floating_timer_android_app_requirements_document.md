# Floating Timer Android App – Requirements Document

## 1. Purpose of the Application
The purpose of this application is to help users become aware of their mobile phone usage time by displaying a **floating timer overlay** whenever the phone is in use. The app provides **periodic sound notifications** at user-defined intervals (e.g., every 5 or 10 minutes) to gently remind users about the duration of their screen time.

This app is designed to be minimal, non-intrusive, and always accessible without interrupting the user’s current activity.

---

## 2. Target Platform
- **Platform**: Android
- **Minimum Android Version**: Android 8.0 (API Level 26) or above (recommended due to background execution and overlay restrictions)
- **Framework (Preferred)**: Flutter (Android-native implementation is also acceptable)

---

## 3. High-Level Features

1. Floating on-screen timer (overlay)
2. Automatic timer start when phone is unlocked
3. Customizable alert intervals (5 min, 10 min, custom)
4. Sound notification at each interval
5. User preferences screen
6. App enable/disable toggle
7. Minimal battery usage

---

## 4. Functional Requirements

### 4.1 Floating Timer Overlay
- A small, movable floating widget displayed on top of all applications.
- Shows elapsed time since the phone was unlocked or screen became active.
- Format example: `MM:SS` or `HH:MM:SS`.
- User can drag and reposition the floating timer anywhere on the screen.
- The overlay should not block critical UI elements of other apps.

---

### 4.2 Timer Behavior
- Timer starts automatically when:
  - Screen is unlocked, OR
  - Screen turns ON (configurable).
- Timer pauses or resets when:
  - Screen is locked, OR
  - Phone goes into idle/sleep mode.
- Timer runs continuously while the screen is active.

---

### 4.3 Notification & Alert System
- The app plays a sound notification at fixed intervals.
- Supported intervals:
  - 5 minutes
  - 10 minutes
  - 15 minutes
  - Custom interval (user-defined, in minutes)
- Sound type:
  - Short, non-intrusive alert sound
- Optional vibration support (future enhancement).

---

### 4.4 User Preferences / Settings Screen

The settings screen must allow users to:

- Enable / disable the floating timer
- Select notification interval
- Enable / disable sound alerts
- Select alert sound (optional)
- Reset timer manually
- Enable app to start automatically on device boot

---

### 4.5 Permissions Handling
The app must request and handle the following permissions gracefully:

- **Draw over other apps** (SYSTEM_ALERT_WINDOW)
- **Foreground service permission**
- **Ignore battery optimizations** (recommended)
- **Receive boot completed** (if auto-start is enabled)

The app should:
- Clearly explain why each permission is required
- Redirect users to system settings if permission is denied

---

## 5. Non-Functional Requirements

### 5.1 Performance
- The app should consume minimal CPU and memory.
- Timer updates should be efficient (e.g., 1-second intervals).

### 5.2 Battery Optimization
- Use foreground services only when required.
- Avoid unnecessary background tasks.

### 5.3 Usability
- Simple UI
- No complex onboarding
- Works silently in the background

### 5.4 Reliability
- App should not crash if permissions are revoked.
- App should recover gracefully after device reboot.

---

## 6. Technical Architecture (Suggested)

### 6.1 Core Components

- **Foreground Service**
  - Manages timer lifecycle
  - Keeps app alive when screen is ON

- **Overlay Window / Floating Widget**
  - Displays timer UI
  - Handles drag gestures

- **Timer Engine**
  - Uses system clock or stopwatch
  - Emits tick events every second

- **Notification Manager**
  - Triggers sound alerts at configured intervals

- **Preferences Manager**
  - Stores user settings using SharedPreferences or local storage

---

## 7. Suggested Flutter Packages (If Flutter is Used)

- `flutter_overlay_window` – Floating overlay support
- `audioplayers` – Sound alerts
- `shared_preferences` – Store user settings
- `flutter_foreground_task` – Foreground service handling
- `permission_handler` – Permission management

---

## 8. App Flow Summary

1. User installs and opens the app
2. App requests required permissions
3. User configures preferences (interval, sound, enable toggle)
4. When phone is unlocked:
   - Timer starts
   - Floating widget appears
5. At every configured interval:
   - Sound alert is played
6. When screen locks:
   - Timer stops or resets

---

## 9. Future Enhancements (Optional)

- Daily / weekly screen-time reports
- App usage categorization
- Silent mode during meetings
- Cloud sync of usage data
- iOS version (with limitations)

---

## 10. Deliverables

- Android APK / App Bundle
- Source code
- Readme / Setup instructions
- Permissions usage explanation

---

## 11. Notes for Developers / AI Code Generators

- Overlay permissions are critical and must be handled carefully.
- Android background execution limits apply.
- Foreground service notification must be visible as per Android rules.
- The floating widget should be minimal and optimized.

---

**End of Document**

