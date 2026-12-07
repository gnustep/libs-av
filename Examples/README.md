# AVFoundation examples

Build the framework and the GNUstep application bundles from the repository
root with a configured GNUstep environment:

```sh
make -j2
make -C Examples -j2
```

- [VideoPlayer](VideoPlayer/README.md): video and audio playback, with seeking.
- [MP3Player](MP3Player/README.md): MP3 playback through AVAudioPlayer, with seeking and volume.
- [MIDIPlayer](MIDIPlayer/README.md): MIDI playback through AVMIDIPlayer.

Each directory contains its source, build rules, launcher, and smoke test.
The launchers use the local framework without requiring installation.
