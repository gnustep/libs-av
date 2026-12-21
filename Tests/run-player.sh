#!/bin/sh
set -eu
test_root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
test_build=$(mktemp -d)
trap 'rm -rf "$test_build"' EXIT HUP INT TERM
test_library="$test_root/AVFoundation/AVFoundation.framework/Versions/0"
ffmpeg -v error -f lavfi -i testsrc2=size=64x48:rate=10:duration=1 \
  -f lavfi -i sine=frequency=440:sample_rate=48000:duration=1 \
  -c:v mpeg4 -c:a aac "$test_build/clip.mp4"
ffmpeg -v error -i "$test_build/clip.mp4" -an -c:v copy "$test_build/silent.mp4"
ffmpeg -v error -i "$test_build/clip.mp4" -vn -c:a copy "$test_build/audio.mp4"
${CC:-clang} $(gnustep-config --objc-flags) -I"$test_root" \
  "$test_root/Tests/player.m" -o "$test_build/player" \
  -L"$test_library" -Wl,-rpath,"$test_library" -lAVFoundation \
  $(gnustep-config --base-libs)
export LD_LIBRARY_PATH="$test_library${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
SDL_AUDIODRIVER=dummy "$test_build/player" "$test_build/clip.mp4" "$test_build/silent.mp4" "$test_build/audio.mp4"
SDL_AUDIODRIVER=unavailable-gsav-test "$test_build/player" "$test_build/clip.mp4" "$test_build/silent.mp4" "$test_build/audio.mp4" \
  --no-device
