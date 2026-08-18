#!/usr/bin/env bash
set -euo pipefail
command -v flutter >/dev/null || { echo "Flutter is not in PATH."; exit 1; }
flutter create --platforms=android,ios --project-name whileaway .
flutter pub get
echo "Platform folders ready. Read PLATFORM-SETUP.md before running on device."
