#!/bin/sh
# Requires ffmpeg, Xvfb, and a built example with a GNUstep GUI backend.
set -eu
example_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
example_tmp=$(mktemp -d)
trap 'rm -rf "$example_tmp"' EXIT HUP INT TERM
ffmpeg -v error -f lavfi -i testsrc2=size=640x360:rate=25:duration=3 \
  -f lavfi -i sine=frequency=440:sample_rate=48000:duration=3 \
  -c:v mpeg4 -c:a aac "$example_tmp/clip.mp4"
SDL_AUDIODRIVER=dummy PLAYER_SNAPSHOT="$example_tmp/frame.png" \
  timeout 30s xvfb-run -a "$example_dir/run-video-player.sh" \
  "$example_tmp/clip.mp4" --smoke
test -s "$example_tmp/frame.png"
