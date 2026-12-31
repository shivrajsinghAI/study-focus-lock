# Study Focus Lock

A cross-platform Flutter app for distraction-free study sessions. Choose a session length, create a passcode, and keep the app on its focus screen until you enter that passcode or the timer ends.

## Get the code

The source is in the private GitHub repository [`shivrajsinghAI/study-focus-lock`](https://github.com/shivrajsinghAI/study-focus-lock). Sign in to GitHub with an account that can access it, then either:

- Select **Code → Download ZIP** on the repository page and extract the ZIP, or
- Clone it with Git:

  ```sh
  git clone https://github.com/shivrajsinghAI/study-focus-lock.git
  cd study-focus-lock
  ```

## What it does

- Runs on Android, iOS, Windows, macOS, Linux, and the web using Flutter.
- Lets you choose a 25-, 50-, or 90-minute study session.
- Asks you to create and confirm a 4–12 digit passcode before starting.
- Requires the passcode to end an active session early.
- Keeps the passcode and timer in memory on your device; nothing is sent to a server.

This is an **in-app focus screen**, not an operating-system lock. It does not disable system controls or prevent you from closing or switching away from the app. Closing the app ends the session, and the passcode is not saved between launches.

## Run the app

1. Install Flutter 3.47 or newer from the [Flutter SDK setup guide](https://docs.flutter.dev/get-started/install).
2. Open a terminal in the downloaded `study-focus-lock` folder and run:

   ```sh
   flutter create --platforms=android,ios,web,windows,macos,linux .
   flutter pub get
   flutter run
   ```

The `flutter create` step generates the platform runner projects. Flutter may also require platform-specific tools: for example, Xcode on macOS to build for iOS, or Android Studio and an Android SDK to build for Android. See Flutter's [platform setup guides](https://docs.flutter.dev/platform-integration).

When the app opens, pick a session length, enter and confirm your passcode, and start focusing. To end early, choose **End session with passcode** and enter the passcode. Otherwise the session ends when the timer reaches zero.

## Run the tests

```sh
flutter analyze
flutter test
```

GitHub Actions runs both checks on pushes to `main` and on pull requests.
