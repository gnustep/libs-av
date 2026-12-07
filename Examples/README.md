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

## License

All applications and supporting files in this directory are licensed under
GNU GPL version 3 or later. See [COPYING](../COPYING) for the full license text.
The AVFoundation library is licensed separately under LGPL version 2 or later.
