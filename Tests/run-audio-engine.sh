#!/bin/sh
set -eu
test_root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
test_build=$(mktemp -d)
trap 'rm -rf "$test_build"' EXIT HUP INT TERM
test_library="$test_root/AVFoundation/AVFoundation.framework/Versions/0"
${CC:-clang} -I"$test_root" $(gnustep-config --objc-flags) \
  "$test_root/Tests/audio-engine.m" -o "$test_build/audio-engine" \
  -L"$test_library" -Wl,-rpath,"$test_library" -lAVFoundation \
  $(gnustep-config --base-libs)
export LD_LIBRARY_PATH="$test_library${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
"$test_build/audio-engine"
if pkg-config --exists sdl2; then
  SDL_AUDIODRIVER=dummy "$test_build/audio-engine" live
  SDL_AUDIODRIVER=unavailable-gsav-test "$test_build/audio-engine" no-device
fi
