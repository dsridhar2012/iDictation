#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "Usage: tool/build.sh <ios|macos|linux|windows>" >&2
  exit 2
fi

dart run tool/sync_readme.dart
flutter build "$1"
