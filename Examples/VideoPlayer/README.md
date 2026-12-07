# Video Player

A small GNUstep AppKit application using this checkout's AVFoundation reader
and `GSAVSampleBuffer` APIs. It displays decoded RGB frames in an aspect-fit
view and sends decoded stereo float audio to SDL2. It does not invoke an
external player or use FFmpeg APIs directly.

Build from the repository root with a configured GNUstep environment:

```sh
make -j2
make -C Examples -j2
Examples/VideoPlayer/run-video-player.sh /path/to/movie.mp4
```

Run without a filename to use the **Open…** button. **Play/Pause** controls
playback; the slider seeks when released. Playback starts automatically when
a file opens. At the end, Play restarts it. Resizing preserves aspect ratio.

The framework needs its FFmpeg media backend (libavformat, libavcodec,
libavutil, libswscale, and libswresample). The example additionally needs
GNUstep GUI and an installed GUI backend. SDL2 is detected with pkg-config at
build time. Without SDL2, or if no audio device opens, playback is silent and
the time display indicates this. The launcher loads the local framework;
installation is unnecessary.

This is an instructional player for local files with a known duration. It
plays the first video and audio tracks. Decoding and seeking run on the UI
thread, so large files and slow codecs can briefly block controls. Timing
uses a monotonic wall clock and a short audio queue; it is not a production
player with audio-clock synchronization. Subtitles, rotation metadata, HDR,
network streaming, and track selection are not implemented.

With ffmpeg and Xvfb available, run the GUI smoke test:

```sh
Examples/VideoPlayer/smoke-test.sh
```

It generates a test movie, uses SDL's dummy audio device, checks open/play/
pause/seek/resume, and captures a rendered frame. It does not test physical
audio hardware. To retain a snapshot when running a supplied test movie:

```sh
PLAYER_SNAPSHOT=/tmp/frame.png \
  Examples/VideoPlayer/run-video-player.sh movie.mp4 --smoke
```

The example source is licensed under GNU GPL version 3 or later.
