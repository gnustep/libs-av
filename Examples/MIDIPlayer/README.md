# MIDI Player

A GNUstep AppKit application demonstrating this checkout's `AVMIDIPlayer`.
It uses the framework's FluidSynth backend, without invoking an external player.

From the repository root, in a configured GNUstep environment:

```sh
make -j2
make -C Examples -j2
Examples/MIDIPlayer/run-midi-player.sh /path/to/song.mid
```

An optional second argument selects a SoundFont:

```sh
Examples/MIDIPlayer/run-midi-player.sh song.mid /path/to/bank.sf2
```

Run without arguments to select a MIDI file with **Open…**. Files start playing
when opened. **Stop** stops playback; **Play** restarts from the beginning.
The speed slider ranges from 0.5× to 2×. **Sound Bank…** selects an SF2 or SF3
file and reloads the current MIDI file. The app also accepts files opened from
the desktop. Errors appear in the window and the log.

Requires GNUstep GUI and a GUI backend, a framework built with FluidSynth,
an installed default SoundFont or an explicitly selected sound bank, and an
available audio driver. The launcher loads the local framework. You can select
a FluidSynth audio driver with `AVFOUNDATION_FLUIDSYNTH_AUDIO_DRIVER`.
When SDL2 development files are detected by pkg-config at build time, the app
also initializes SDL audio when the `sdl2` driver is explicitly selected.

This example deliberately uses Stop/Restart: the current framework destroys
its synthesizer on Stop. Displayed playback time is the backend's estimate;
tempo changes can affect it. It does not implement pause or seeking.

With Python 3, Xvfb, a default SoundFont, SDL2 development files, and
FluidSynth's SDL2 driver:

```sh
Examples/MIDIPlayer/smoke-test.sh
```

The test generates a MIDI file and checks playback progress, speed changes,
stop, and restart using SDL's dummy audio device. It does not test speakers.

The example source is licensed under GNU GPL version 3 or later.
