<!--
Copyright (C) 2022-2026 Free Software Foundation, Inc.

Author: Gregory John Casamento <greg.casamento@gmail.com>

This file is part of GNUstep.
-->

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

### AVAssetCache

`[urlAsset assetCache]` exposes offline availability for an existing local
media file. `isPlayableOffline` requires an asset recognized as playable and
a readable, nonempty regular file. The cache rechecks file availability on
each query, including after the asset has been released.

Remote URLs, missing files, and directories have no cache. HLS download
caching and alternate media selection caching are not implemented;
`mediaSelectionOptionsInMediaSelectionGroup:` returns an empty array.
Playability recognition uses the existing `AVURLAsset` implementation.

Run the cache regression test after building:

```bash
sh Tests/run-asset-cache.sh
```

### AVAssetDownloadConfiguration

Create a download configuration with
`+downloadConfigurationWithAsset:title:`. It retains the asset and copies
the title; both arguments are required. Artwork and auxiliary content arrays
are copied on assignment. Each configuration owns a primary content
configuration and starts with one auxiliary content configuration using
automatic selection. Auxiliary optimization defaults to `YES`; interstitial
downloads default to `NO`.

`AVAssetDownloadContentConfiguration` stores copied arrays of variant
qualifiers and media selections and supports `NSCopying`. Copying a content
configuration creates an independently editable configuration, retaining the
objects inside its arrays. Interstitial criteria are stored as copied arrays
per media characteristic; an empty array clears that characteristic's list.

These classes store configuration. The download session supports local-file
copies; HTTP/HLS transfer, variant evaluation, and platform-specific default
auxiliary selection remain unavailable.

Run the regression tests after building:

```bash
sh Tests/run-asset-download-configuration.sh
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

## Portable implementation status

[The class inventory](IMPLEMENTATION_STATUS.md) lists all 159 initially empty
classes and distinguishes portable behavior from unavailable backends.
Portable additions include composition track management, metadata groups,
media-selection filtering, volume ramps, queues, and capture configuration.
Unsupported services report errors instead of claiming successful work.

AVAssetDownloadTask and AVAssetDownloadURLSession support asynchronous
local-file copies with cancellation, suspension, byte progress, and delegate
completion callbacks. HTTP/HLS downloads and persistent background sessions
remain unavailable. Loaded playable time ranges are not inferred from bytes.

Run the local build and regression suite with:

```bash
sh Tests/run-all.sh
```
