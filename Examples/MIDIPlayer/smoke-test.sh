#!/bin/sh
# Requires Python 3, Xvfb, a default SoundFont and FluidSynth's SDL2 driver.
set -eu
example_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
example_tmp=$(mktemp -d)
trap 'rm -rf "$example_tmp"' EXIT HUP INT TERM
python3 - "$example_tmp/scale.mid" <<'PY'
import struct
import sys

# Format 0, 480 ticks per quarter note, eight half-second notes.
track = bytearray.fromhex('00 ff 51 03 07 a1 20 00 c0 00')
for note in (60, 62, 64, 65, 67, 69, 71, 72):
    track.extend((0, 0x90, note, 96, 0x83, 0x60, 0x80, note, 0))
track.extend(bytes.fromhex('00 ff 2f 00'))
with open(sys.argv[1], 'wb') as midi:
    midi.write(b'MThd' + struct.pack('>IHHH', 6, 0, 1, 480))
    midi.write(b'MTrk' + struct.pack('>I', len(track)) + track)
PY
AVFOUNDATION_FLUIDSYNTH_AUDIO_DRIVER=sdl2 SDL_AUDIODRIVER=dummy \
  timeout 45s xvfb-run -a "$example_dir/run-midi-player.sh" \
  "$example_tmp/scale.mid" --smoke
