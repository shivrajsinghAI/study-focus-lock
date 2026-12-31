# Study Focus Lock

A cross-platform Flutter app for distraction-free study sessions. Choose a session length, create a passcode, and keep the app on its focus screen until you enter that passcode or the timer ends.

## What it does

- Runs on Android, iOS, Windows, macOS, Linux, and the web using Flutter.
- Keeps the passcode and timer in memory on your device; nothing is sent to a server.
- Requires the passcode to end an active session early.

This is an **in-app focus screen**, not an operating-system lock. It does not disable system controls or prevent you from closing or switching away from the app. Closing the app ends the session, and the passcode is not saved between launches.

## Run it

Install the [Flutter SDK](https://docs.flutter.dev/get-started/install), then from this repository:

```sh
flutter create --platforms=android,ios,web,windows,macos,linux .
flutter pub get
flutter run
```

The `flutter create` step generates the native runner projects for the platforms you want to build.

To run the tests:

```sh
flutter test
```
