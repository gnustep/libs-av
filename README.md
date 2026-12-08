# libs-av

A GNUstep implementation of the AVFoundation library, based on FFmpeg (libavformat/libavcodec/libavutil) for media I/O and FluidSynth for MIDI playback.

## Requirements

- GNUstep (base, gui, and back libraries)
- FFmpeg (libavformat, libavcodec, libavutil)
- FluidSynth (optional, for MIDI playback)

## Building

```bash
. /System/Library/Makefiles/GNUstep.sh
make
```

## Documentation

Generate the API reference with GNUstep's `autogsdoc` tool:

```bash
make documentation
```

You can also run `make -C Documentation` directly. Open
`Documentation/AVFoundation/AVFoundation.html` for the framework overview
and API index. Generated HTML, gsdoc files, and indexes stay under
`Documentation/AVFoundation/`. Run `make -C Documentation clean` to remove
them while preserving the hand-written framework introduction.

## Supported Formats

**Audio**: aac, aif, aiff, caf, m4a, mp3, wav  
**Video**: m4v, mov, mp4, mpeg, mpg

## Reading Metadata

The framework can read metadata (ID3 tags, etc.) from media files using `AVAsset`.

### Example: Reading song metadata from an MP3 file

```objc
#import <AVFoundation/AVFoundation.h>

AVURLAsset *asset = [AVURLAsset alloc] initWithURL: [NSURL fileURLWithPath: @"song.mp3"]
                                           options: nil];

for (AVMetadataItem *item in [asset commonMetadata])
{
    NSLog(@"Key: %@  (%@)  Value: %@",
        [item key], [item keySpace], [item stringValue]);
}

// Access specific metadata:
for (AVMetadataItem *item in [asset commonMetadata])
{
    if ([[item key] isEqualToString: AVMetadataCommonKeyTitle])
    {
        NSLog(@"Title: %@", [item stringValue]);
    }
    else if ([[item key] isEqualToString: AVMetadataCommonKeyArtist])
    {
        NSLog(@"Artist: %@", [item stringValue]);
    }
    else if ([[item key] isEqualToString: AVMetadataCommonKeyAlbumName])
    {
        NSLog(@"Album: %@", [item stringValue]);
    }
    else if ([[item key] isEqualToString: AVMetadataCommonKeyComposer])
    {
        NSLog(@"Composer: %@", [item stringValue]);
    }
    else if ([[item key] isEqualToString: AVMetadataCommonKeyGenre])
    {
        NSLog(@"Genre: %@", [item stringValue]);
    }
}
```

### Cover Art

Cover art is returned as `NSData` via `AVMetadataCommonKeyArtwork`:

```objc
for (AVMetadataItem *item in [asset commonMetadata])
{
    if ([[item key] isEqualToString: AVMetadataCommonKeyArtwork])
    {
        NSData *imageData = [item value]; // NSData containing the image
        // Save to file, display in an image view, etc.
        [imageData writeToFile: @"cover.jpg" atomically: NO];
    }
}
```

### Metadata Key Spaces

- **AVMetadataKeySpaceCommon** — Cross-format common metadata keys (title, artist, album, etc.)
- **AVMetadataKeySpaceID3** — Raw ID3/FFmpeg metadata keys (used when no common key mapping exists)

### Available Common Metadata Keys

| Constant                     | FFmpeg key      | Description           |
|------------------------------|-----------------|-----------------------|
| `AVMetadataCommonKeyTitle`   | title           | Song / track title    |
| `AVMetadataCommonKeyArtist`  | artist          | Artist name           |
| `AVMetadataCommonKeyAlbumName` | album         | Album name            |
| `AVMetadataCommonKeyComposer`  | composer      | Composer name         |
| `AVMetadataCommonKeyGenre`   | genre           | Genre                 |
| `AVMetadataCommonKeyTrackNumber` | track       | Track number          |
| `AVMetadataCommonKeyCreationDate` | date       | Creation/recording date |
| `AVMetadataCommonKeySoftware` | encoder        | Encoding software     |
| `AVMetadataCommonKeyArtwork` | (attached pic)  | Cover art (NSData)    |

## Classes

### AVAsset / AVURLAsset

The main class for inspecting media assets. Create with `[AVURLAsset initWithURL:options:]`.

```objc
- (CMTime) duration;
- (BOOL) isPlayable;
- (NSArray *) tracks;
- (NSArray *) tracksWithMediaType: (NSString *)mediaType;
- (NSArray *) commonMetadata;  // Array of AVMetadataItem
```

### AVMetadataItem

Represents a single metadata key-value pair.

```objc
- (id) key;                    // The metadata key (NSString for common/ID3 keys)
- (NSString *) keySpace;       // Namespace: AVMetadataKeySpaceCommon, AVMetadataKeySpaceID3, etc.
- (id) value;                  // The value (NSString or NSData for artwork)
- (NSString *) stringValue;    // Convenience accessor for string display
- (NSNumber *) numberValue;    // Convenience accessor when value is numeric
```

### AVAssetTrack

Represents a single media track (audio, video, or subtitle).

### AVPlayer / AVAudioPlayer / AVMIDIPlayer

Playback classes for audio, video, and MIDI files.

`AVAudioPlayer` decodes local audio files or `NSData` using the FFmpeg media
backend and plays through SDL2 (detected by pkg-config). It supports duration,
currentTime seeking, play/pause/stop, volume, and finite or infinite looping.
Invalid sources fail initialization with an error; unavailable audio output
makes prepareToPlay/play return NO (the GNUstep error accessor gives details).
PCM is decoded synchronously into memory at initialization; long recordings
can take substantial time and memory. Playback uses an audio callback and does
not require AppKit or a running UI timer. Control methods should be called
from one thread. Stop releases the device and preserves currentTime; seek to
zero to restart. Delegate callbacks, metering, and playback-rate control are
not implemented.

Run `Tests/run-audio-player.sh` with FFmpeg and SDL2 available to exercise MP3
playback with a dummy audio device and verify audio-device failure handling.

## Player examples

See [Examples/README.md](Examples/README.md) for the AppKit video, MP3, and MIDI players,
build instructions, and GUI smoke tests.

## License

The library is licensed under LGPL version 2 or later. The applications in
`Examples/` are licensed under GPL version 3 or later. See
[LICENSE.md](LICENSE.md) for scope and links to the full license texts.
