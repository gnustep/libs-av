#!/bin/sh
# Requires ffmpeg, Xvfb, and a built example with a GNUstep GUI backend.
set -eu
example_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
example_tmp=$(mktemp -d)
trap 'rm -rf "$example_tmp"' EXIT HUP INT TERM
printf '1\n00:00:00,200 --> 00:00:02,500\nFirst line\nSecond line\n' > "$example_tmp/sub.srt"
ffmpeg -v error -f lavfi -i testsrc2=size=640x360:rate=25:duration=3 \
  -f lavfi -i sine=frequency=440:sample_rate=48000:duration=3 \
  -i "$example_tmp/sub.srt" -c:s mov_text -c:v mpeg4 -c:a aac "$example_tmp/clip.mp4"
SDL_AUDIODRIVER=dummy PLAYER_SNAPSHOT="$example_tmp/frame.png" \
  timeout 30s xvfb-run -a "$example_dir/run-av-player.sh" \
  "$example_tmp/clip.mp4" --smoke --check-subtitles
test -s "$example_tmp/frame.png"

printf '1\n00:00:00,200 --> 00:00:02,500\n<i>Second, embedded</i>\n' > "$example_tmp/second.srt"
printf '1\n00:00:00,200 --> 00:00:02,500\nExternal\n' > "$example_tmp/external.srt"
ffmpeg -v error -i "$example_tmp/clip.mp4" -i "$example_tmp/sub.srt" \
  -i "$example_tmp/second.srt" -map 0:v -map 1:s -map 2:s -c:v copy \
  -c:s ass "$example_tmp/tracks.mkv" -map 0:v -c:v copy "$example_tmp/bare.mp4"
PLAYER_TEST_SUBTITLE="$example_tmp/external.srt" \
  timeout 30s xvfb-run -a "$example_dir/run-av-player.sh" \
  "$example_tmp/tracks.mkv" --smoke --check-subtitles
timeout 30s xvfb-run -a "$example_dir/run-av-player.sh" \
  "$example_tmp/bare.mp4" --smoke --check-no-subtitles
