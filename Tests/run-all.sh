#!/bin/sh
set -eu

test_root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
make -C "$test_root" -j2
python3 "$test_root/Tests/audit-empty-classes.py"
for test_name in asset-cache asset-download-configuration asset-download-task \
                 asset-download-session portable-models audio-engine
do
  sh "$test_root/Tests/run-$test_name.sh"
done

if pkg-config --exists sdl2; then
  sh "$test_root/Tests/run-speech.sh"
  if command -v ffmpeg >/dev/null && pkg-config --exists libavcodec libavformat libavutil libswscale libswresample; then
    sh "$test_root/Tests/run-player.sh"
    sh "$test_root/Tests/run-portable-media.sh"
  fi
fi
