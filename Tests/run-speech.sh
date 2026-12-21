#!/bin/sh
set -eu
test_root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
test_build=$(mktemp -d)
trap 'rm -rf "$test_build"' EXIT HUP INT TERM
test_library="$test_root/AVFoundation/AVFoundation.framework/Versions/0"
${CC:-clang} $(gnustep-config --objc-flags) -I"$test_root" \
  "$test_root/Tests/speech.m" -o "$test_build/speech" \
  -L"$test_library" -Wl,-rpath,"$test_library" -lAVFoundation \
  $(gnustep-config --base-libs)
export LD_LIBRARY_PATH="$test_library${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
SDL_AUDIODRIVER=dummy "$test_build/speech"
SDL_AUDIODRIVER=unavailable-gsav-test "$test_build/speech" \
  --no-device
