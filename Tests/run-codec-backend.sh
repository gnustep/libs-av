#!/bin/sh
set -eu

test_root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
test_build=$(mktemp -d)
trap 'rm -rf "$test_build"' EXIT HUP INT TERM
test_library="$test_root/AVFoundation/AVFoundation.framework/Versions/0"
ffmpeg -v error -f lavfi -i testsrc2=size=64x48:rate=10:duration=1 \
  -f lavfi -i sine=frequency=440:sample_rate=48000:duration=1 \
  -c:v mpeg4 -bf 2 -c:a flac -threads 1 "$test_build/input.mkv"
ffmpeg -v error -i "$test_build/input.mkv" -map 0:v:0 -frames:v 1 \
  -pix_fmt rgb24 -f rawvideo "$test_build/first.rgb"
${CC:-clang} $(gnustep-config --objc-flags) -I"$test_root" \
  "$test_root/Tests/codec-backend.m" -o "$test_build/codec-backend" \
  -L"$test_library" -Wl,-rpath,"$test_library" -lAVFoundation \
  $(gnustep-config --base-libs)
LD_LIBRARY_PATH="$test_library${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}" \
  "$test_build/codec-backend" "$test_build"
python3 "$test_root/Tests/verify-codec-output.py" "$test_build"
