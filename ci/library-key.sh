#!/usr/bin/env bash
set -euo pipefail

build=tdesktop/Telegram/build
files=(
  "$build/prepare/prepare.py" "$build/prepare/msvc.py" "$build/qt_version.py"
  "$build/prepare/breakpad/CMakeLists.txt" "$build/libraries_prune.sh"
  tdesktop/cmake/external/angle/qt.cmake
)

case "$1" in
  windows)
    files+=("$build/prepare/win.bat" mad/ci/msvc.cmd)
    prefix="mad-win64d-v2-$SDK-$VCVARS_VER"
    runtime=$(python -V)
    ;;
  macos)
    files+=("$build/prepare/mac.sh" mad/ci/macos-setup.sh)
    xcode=$(xcodebuild -version)
    sdk=$(xcrun --sdk macosx --show-sdk-version)
    runtime="$xcode $sdk ${MACOSX_DEPLOYMENT_TARGET:-default}"
    prefix="macos-v2-$(printf '%s' "$runtime" | git hash-object --stdin | cut -c1-12)"
    ;;
  *) exit 2 ;;
esac

inputs_hash=$( { printf '%s\n' "$runtime"; git hash-object --no-filters "${files[@]}"; } | git hash-object --stdin | cut -c1-16)
echo "$prefix-$inputs_hash"
