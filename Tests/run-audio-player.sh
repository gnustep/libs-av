#!/bin/sh
set -eu
test_root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
test_build=$(mktemp -d)
trap 'rm -rf "$test_build"' EXIT HUP INT TERM
test_library="$test_root/AVFoundation/AVFoundation.framework/Versions/0"
ffmpeg -v error -f lavfi -i sine=frequency=440:duration=1 \
  -c:a libmp3lame "$test_build/tone.mp3"
${CC:-clang} $(gnustep-config --objc-flags) -I"$test_root" \
  "$test_root/Tests/audio-player.m" -o "$test_build/audio-player" \
  -L"$test_library" -Wl,-rpath,"$test_library" -lAVFoundation \
  $(gnustep-config --base-libs)
export LD_LIBRARY_PATH="$test_library${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
SDL_AUDIODRIVER=dummy "$test_build/audio-player" "$test_build/tone.mp3"
SDL_AUDIODRIVER=unavailable-gsav-test "$test_build/audio-player" \
  "$test_build/tone.mp3" --no-device
