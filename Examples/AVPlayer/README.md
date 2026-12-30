# AVPlayer

The application uses `AVPlayer` for local playback and attaches an
`AVPlayerItemVideoOutput` to receive RGB frames. The AppKit view draws
the latest frame and refreshes the controls. The framework manages the
clock, decoding, seeking, audio output and end notifications.

Build from the repository root with a configured GNUstep environment:

```sh
make -j2
make -C Examples -j2
Examples/AVPlayer/run-av-player.sh /path/to/movie.mp4
```

Run without a filename to use the **Open…** button. **Play/Pause** controls
playback; the slider seeks when released. Playback starts automatically when
a file opens. At the end, Play restarts it. Resizing preserves aspect ratio.

The player displays the first supported embedded text track automatically.
Use **Open Subtitles…** to replace it with a local UTF-8 SRT or WebVTT file.
**Toggle Subtitles** hides or shows the current cues. Opening another video
resets the subtitle selection.

The framework needs its FFmpeg media backend (libavformat, libavcodec,
libavutil, libswscale, and libswresample). The example additionally needs
GNUstep GUI and an installed GUI backend. The framework detects SDL2 with pkg-config at
build time. Without SDL2, or if no audio device opens, playback is silent and
the time display indicates this. The launcher loads the local framework;
installation is unnecessary.

This is an instructional player for local files with a known duration. It
plays the first video and audio tracks. Decoding and seeking run on the UI
thread, so large files and slow codecs can briefly block controls. Playback follows consumed SDL audio samples when available and
uses a monotonic clock for silent video. Rotation metadata, HDR,
network streaming, and audio/video track selection are not implemented.

With ffmpeg and Xvfb available, run the GUI smoke test:

```sh
Examples/AVPlayer/smoke-test.sh
```

It generates a test movie, uses SDL's dummy audio device, checks open/play/
pause/seek/resume, and captures a rendered frame. It does not test physical
audio hardware. To retain a snapshot when running a supplied test movie:

```sh
PLAYER_SNAPSHOT=/tmp/frame.png \
  Examples/AVPlayer/run-av-player.sh movie.mp4 --smoke
```

The example source is licensed under GNU GPL version 3 or later.
