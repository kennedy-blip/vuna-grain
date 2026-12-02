# VunaGrain
Offline-first grain drying, moisture shrinkage, storage safety and dispatch ledger built in Dart/Flutter.

## Run
Flutter 3.24+: `flutter pub get` then `flutter run`.
## Web
`flutter build web --release --wasm`; deploy `build/web`. The Vercel build script requires Flutter in the build image; standard Vercel Node images do not include Flutter by default. GitHub Actions builds a web artifact.
## Android
`flutter build apk --release`; output `build/app/outputs/flutter-apk/app-release.apk`. CI attaches APKs to GitHub Releases.
## Safety and data
Drying time is indicative only. Verify with calibrated meters, representative sampling and current standards. Moisture readings do not prove absence of aflatoxin; use qualified laboratory testing where indicated. Data persists locally per device/browser; no cloud sync.