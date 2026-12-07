# MP3 Player

A GNUstep AppKit MP3 player using `AVAudioPlayer`. Open a file to start playback,
use Play/Pause to pause or resume, drag the position slider to seek, and adjust
Volume. Stop resets the position; Play after completion restarts the song.
Errors appear in the status display.

From the repository root:

```sh
make -j2
make -C Examples -j2
Examples/MP3Player/run-mp3-player.sh /path/to/song.mp3
```

Run without a filename to choose a file with **Open…**. The launcher uses the
local framework without installation.

Requires GNUstep GUI and a GUI backend, plus framework builds with the FFmpeg
media libraries (libavformat, libavcodec, libavutil, libswscale, libswresample)
and SDL2 development packages. SDL2 is used by the framework; the application
has no direct decoder or audio-device code. Missing output support or a failed
audio device produces an error rather than silent playback.

The framework decodes the entire file to 48 kHz stereo float PCM before
playback (about 23 MB per minute). Opening large files can block the UI and
consume substantial memory. This example is intended for local songs; it
has no playlist, streaming, or metadata browser.

With ffmpeg (libmp3lame encoder), Xvfb, and timeout available:

```sh
Examples/MP3Player/smoke-test.sh
Tests/run-audio-player.sh
```

The GUI smoke test generates a four-second MP3 and exercises open, play,
progress, pause, seek, volume, resume, and stop. Framework tests also cover
invalid input, NSData loading, completion, looping, and audio-device errors.
Both use SDL's dummy driver and do not verify physical audio hardware.

The example source is licensed under GNU GPL version 3 or later.
