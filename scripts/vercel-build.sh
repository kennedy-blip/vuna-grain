#!/usr/bin/env bash
set -euo pipefail
command -v flutter >/dev/null 2>&1 || { echo "Flutter SDK required in Vercel build image"; exit 1; }
flutter pub get
flutter build web --release --wasm
