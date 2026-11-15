#!/usr/bin/env bash
set -euo pipefail

flutter create --platforms=ios,macos,linux,windows .
flutter pub get
dart run tool/sync_readme.dart
