# Daybook — offline field visits

A small Flutter app for agents logging shop visits throughout the day. Visits are written to device preferences before the app tries its sync endpoint, so a failed request never discards a visit.

## Run it

Requires Flutter. From this directory:

```sh
flutter pub get
flutter run
```

Use an Android or iOS emulator, or a connected device. The app starts on today's visits; tap **Log a visit** to add a shop, choose an outcome, and optionally leave a note. Restarting the app keeps the visit list on the device.

## Sync behavior

Each visit starts as **Waiting to sync**. The included `FakeSyncEndpoint` is a local stand-in for a server: it fails the first request for each visit and accepts the next one. The visit remains saved and shows a **Retry** action after failure; retrying marks it synced. No network service or credentials are needed. The repository, endpoint, and storage are separated so a real API can replace the stub.

## Check it

```sh
flutter test
```

The tests cover persistence across a failed request, successful retry, and today's local calendar date filter.

## What I'd do next

Replace shared preferences with a transactional local database and add background retry when connectivity returns. Shared preferences is adequate for this tiny demo, but a database is safer as visit volume grows or sync needs to happen in the background.
