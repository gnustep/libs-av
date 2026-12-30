#!/bin/sh
set -eu

test_root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
test_build=$(mktemp -d)
trap 'rm -rf "$test_build"' EXIT HUP INT TERM
test_library="$test_root/AVFoundation/AVFoundation.framework/Versions/0"
printf '1\n00:00:00,100 --> 00:00:00,800\nCaption\n' > "$test_build/sub.srt"
printf 'WEBVTT\n\n00:00:00.100 --> 00:00:00.300\nCafé\nLine two\n\n00:00:00.200 --> 00:00:00.700\nOverlap\n' > "$test_build/sub.vtt"
ffmpeg -v error -f lavfi -i color=red:size=64x48:rate=10:duration=1 \
  -f lavfi -i color=blue:size=64x48:rate=10:duration=1 \
  -f lavfi -i anullsrc=r=48000:cl=mono:d=1 \
  -f lavfi -i anullsrc=r=44100:cl=stereo:d=1 \
  -i "$test_build/sub.srt" -i "$test_build/sub.vtt" -map 0 -map 1 -map 2 -map 3 -map 4 -map 5 -c:s srt -c:v ffv1 -c:a pcm_s16le "$test_build/input.mkv"
# Pop on "HI" at one second, then clear it at three seconds.
printf 'Scenarist_SCC V1.0\n\n00:00:01:00\t9420 94f8 c849 942f\n\n00:00:03:00\t942c\n\n00:00:04:00\t942c\n\n' > "$test_build/cc.scc"
ffmpeg -v error -f lavfi -i color=red:size=64x48:rate=10:duration=5 \
  -i "$test_build/cc.scc" -map 0:v -map 1:s -c:v mpeg4 -c:s copy "$test_build/cc.mov"
${CC:-clang} $(gnustep-config --objc-flags) -I"$test_root" \
  "$test_root/Tests/portable-media.m" -o "$test_build/portable-media" \
  -L"$test_library" -Wl,-rpath,"$test_library" -lAVFoundation \
  $(gnustep-config --base-libs)
export LD_LIBRARY_PATH="$test_library${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export SDL_AUDIODRIVER=dummy
if pkg-config --exists cairo; then export TEST_CAPTIONS=1; fi
if pkg-config --exists x11 && command -v xvfb-run >/dev/null; then
  xvfb-run -a -s '-screen 0 160x120x24' "$test_build/portable-media" "$test_build" --screen
else
  "$test_build/portable-media" "$test_build"
fi
