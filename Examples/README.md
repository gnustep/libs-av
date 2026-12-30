# AVFoundation examples

Build the framework and the GNUstep application bundles from the repository
root with a configured GNUstep environment:

```sh
make -j2
make -C Examples -j2
```

- [AVPlayer](AVPlayer/README.md): video and audio playback, with seeking.
- [MP3Player](MP3Player/README.md): MP3 playback through AVAudioPlayer, with seeking and volume.
- [MIDIPlayer](MIDIPlayer/README.md): MIDI playback through AVMIDIPlayer.

Each directory contains its source, build rules, launcher, and smoke test.
The launchers use the local framework without requiring installation.

## Installation and removal

Run `make install` from the repository root to build and install AVFoundation,
all three players, and their command-line launchers. For a system installation,
use `make install GNUSTEP_INSTALLATION_DOMAIN=SYSTEM` with write access to
the system directories.

From the repository root, run `make -C Examples uninstall` to remove only
the player apps and their command-line launchers. Run `make uninstall` to
remove the players and AVFoundation together. Use the same installation
domain as the install, for example `make uninstall GNUSTEP_INSTALLATION_DOMAIN=SYSTEM`
for a system installation.

## License

All applications and supporting files in this directory are licensed under
GNU GPL version 3 or later. See [COPYING](../COPYING) for the full license text.
The AVFoundation library is licensed separately under LGPL version 2 or later.
