# Daybook — offline field visits

A small Flutter app for field agents to log shop visits throughout the day. Visits are saved on the phone before a sync attempt, so a failed request never discards a visit.

## Screenshots

| Today's visits | Log a visit |
| --- | --- |
| ![Today's visits with sync statuses and retry action](screenshots/today-visits.jpeg) | ![New visit form](screenshots/visit-form.jpeg) |

## Install Flutter

This project was built with **Flutter 3.50.0 stable**, which bundles **Dart 3.14.0**. The `pubspec.yaml` requires Dart `^3.14.0`; use Flutter 3.50.0 for the same toolchain, or another Flutter release that bundles Dart 3.14.0 or newer and less than 4.0.0.

1. Download the Flutter **3.50.0 stable** SDK for your operating system from the [Flutter SDK archive](https://docs.flutter.dev/install/archive), then extract it to a folder without spaces. For example, on Windows use `C:\src\flutter`.
2. Add the SDK's `bin` directory to your `PATH` (for the example above: `C:\src\flutter\bin`). Follow the official [PATH setup instructions](https://docs.flutter.dev/install/add-to-path) for Windows, macOS, or Linux, then close and reopen your terminal.
3. Check the install with:

   ```sh
   flutter --version
   flutter doctor
   ```

   Confirm the Flutter and Dart versions above. To run on Android, install Android Studio and its Android SDK, start an emulator or connect an Android phone with USB debugging enabled, then follow any Android setup actions reported by `flutter doctor` (including `flutter doctor --android-licenses` if requested). iOS builds require macOS and Xcode.

## Run the app

Clone this repository, open a terminal in its folder, and run:

```sh
flutter pub get
flutter run
```

Choose an emulator or connected device if Flutter asks. The app opens on today's visits; tap **Log a visit** to enter a shop, choose an outcome, and optionally leave a note. Visits remain on the device after restarting the app.

## Project structure

- `lib/screens/` contains the visits list and visit form screens.
- `lib/widgets/` contains the visit card, sync summary, empty state, and form label.
- `lib/models/` contains the visit model and outcome types.
- `lib/data/` contains the local visit store; `lib/repositories/` coordinates saving and sync.
- `lib/services/` contains the sync endpoint interface, fake endpoint, and sync error.
- `lib/utils/` contains date and form helpers.

## Sync behavior

Each visit starts as **Waiting to sync**. `FakeSyncEndpoint` is a local stand-in for a server: it fails the first request for each visit and accepts the next one. The visit stays saved and shows a **Retry** action after a failure; retrying marks it synced. No network service or credentials are needed. The repository, endpoint, and storage are separated so a real API can replace the stub.

## Check it

```sh
flutter test
```

The tests cover keeping a visit after a failed request, successful retry, and today's local calendar date filter.

## What I'd do next

Replace shared preferences with a transactional local database and add background retry when connectivity returns. Shared preferences is adequate for this small demo, but a database is safer as visit volume grows or sync needs to happen in the background.
