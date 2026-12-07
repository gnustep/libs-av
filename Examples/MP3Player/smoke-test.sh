#!/bin/sh
set -eu
example_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
example_tmp=$(mktemp -d)
trap 'rm -rf "$example_tmp"' EXIT HUP INT TERM
ffmpeg -v error -f lavfi -i sine=frequency=440:duration=4 \
  -c:a libmp3lame "$example_tmp/tone.mp3"
SDL_AUDIODRIVER=dummy timeout 30s xvfb-run -a \
  "$example_dir/run-mp3-player.sh" "$example_tmp/tone.mp3" --smoke
