# libs-av

A GNUstep implementation of the AVFoundation library, based on FFmpeg (libavformat/libavcodec/libavutil) for media I/O and FluidSynth for MIDI playback.

## Requirements

- GNUstep (base, gui, and back libraries)
- FFmpeg (libavformat, libavcodec, libavutil)
- FluidSynth (optional, for MIDI playback)
- SDL2 (optional, for audio output)
- eSpeak NG runtime and voice data (optional, for offline speech synthesis)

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

### AVAudioEngine and built-in audio units

Connect an `AVAudioSourceNode` or `AVAudioUnitMIDIInstrument` through effects
to the main mixer. Mixers accept multiple inputs. Each node feeds one
destination. The graph uses one sample rate and channel count throughout,
with one float PCM buffer per channel. The following example renders a
short A4 tone through a delay without an audio device.

```objc
AVAudioEngine *engine = [[AVAudioEngine alloc] init];
AVAudioFormat *format = [[AVAudioFormat alloc]
  initStandardFormatWithSampleRate: 48000 channels: 2];
AVAudioPCMBuffer *buffer = [[AVAudioPCMBuffer alloc]
  initWithPCMFormat: format frameCapacity: 4096];
AVAudioUnitMIDIInstrument *tone = [[AVAudioUnitMIDIInstrument alloc] init];
AVAudioUnitDelay *delay = [[AVAudioUnitDelay alloc] init];
NSError *error = nil;

[delay setDelayTime: 0.025];
[engine attachNode: tone];
[engine attachNode: delay];
[engine connect: tone to: delay format: format];
[engine connect: delay to: [engine mainMixerNode] format: format];
if ([engine enableManualRenderingMode: AVAudioEngineManualRenderingModeOffline
                               format: format maximumFrameCount: 4096 error: &error]
    && [engine startAndReturnError: &error])
  {
    [tone sendMIDIEvent: 0x90 data1: 69 data2: 100];
    if ([engine renderOffline: 4096 toBuffer: buffer error: &error]
        == AVAudioEngineManualRenderingStatusSuccess)
      NSLog(@"Rendered %u frames", [buffer frameLength]);
  }
if (error) NSLog(@"%@", error);
[engine stop];
[tone release];
[delay release];
[engine release];
[buffer release];
[format release];
```

For live output, leave manual mode disabled and start the engine with SDL2
available. Keep the engine alive while it plays. Source callbacks run on the
SDL audio thread during playback and on the caller's thread during offline
rendering. Supply audio through the provided buffers. Avoid blocking or
controlling the engine inside a callback. A live source error silences the
output and is available through `lastRenderStatus`. Stop before restarting
after an error. Pause preserves sample time and effect history, reset clears
them, and stop also releases rendering resources.

The component manager discovers the built-in EQ, delay, reverb and sine
instrument. Parameters and `fullState` share the live effect settings.
The MIDI instrument handles note on, note off and all notes off, with a
single shared set of pitches across MIDI channels. External Audio Unit
plug-ins, hardware input and sample-rate conversion are unsupported.
Run `sh Tests/run-audio-engine.sh` to check the graph and effects.

### AVSpeechSynthesizer

Install the eSpeak NG shared library and voice data (on Debian,
`libespeak-ng1` and `espeak-ng-data`). The framework loads them at runtime.
No speech service or network connection is required.

```objc
AVSpeechSynthesizer *synth = [[AVSpeechSynthesizer alloc] init];
AVSpeechUtterance *line =
  [AVSpeechUtterance speechUtteranceWithString: @"Welcome to GNUstep."];
[line setVoice: [AVSpeechSynthesisVoice voiceWithLanguage: @"en-US"]];
[synth speakUtterance: line];
// Keep synth for playback controls. Release it when done.
```

Speech runs on a worker thread and renders one utterance at a time into
memory. Each synthesizer queues requests in order. Rate, pitch, volume,
pre/post delays, immediate and word-boundary controls are supported.
Delegate events run on the main run loop. Clear the unretained delegate
before releasing it. Playback uses SDL2. For device-free PCM output use
`writeUtterance:toBufferCallback:`. The callback receives mono float
`AVAudioPCMBuffer` objects and a final empty buffer on success.
If the runtime is missing, `speechVoices` is empty. Failed requests
signal cancellation and set the synthesizer's GNUstep `error` accessor.

### AVPlayer video playback

Use `AVPlayer` on a thread with an active run loop. Attach an
`AVPlayerItemVideoOutput` to the current item to receive scheduled RGB24
samples through `copySampleBufferForItemTime:itemTimeForDisplay:`.
The player handles local files of known duration, the first audio and
video tracks, pause, seek, positive rates and end notifications.
`AVQueuePlayer` advances automatically. Video can play silently without
SDL2. Decoding and seeking run on the caller's run loop and may block
briefly. Rate changes affect pitch. `AVPlayerLayer` exposes the
current RGB frame through `copyCurrentSampleBuffer`. Attach a metadata output
to query timed ID3 events.
Network streams and CoreVideo pixel buffers remain unsupported.

### Subtitles

Attach an `AVPlayerItemLegibleOutput` to opt into subtitles for an item.
Attachment synchronously reads the first supported embedded text track.
Supported formats include UTF-8 SubRip, WebVTT, MOV text, ASS dialogue,
plain text packets and embedded EIA-608 closed-caption tracks.
Bitmap subtitles and styled text rendering are unsupported.

```objc
AVPlayerItemLegibleOutput *subtitles = [AVPlayerItemLegibleOutput new];
[item addOutput: subtitles];
NSArray *lines = [item subtitleStringsAtTime: [player currentTime]];
// Use lines for custom drawing, or let AVPlayerLayer draw the text.
[subtitles release];  // The item retains its outputs.
```

To use a separate SRT or WebVTT file, call
`[subtitles loadCuesFromAsset: [AVAsset assetWithURL: fileURL]]`.
To choose another embedded track, pass a track from
`[asset tracksWithMediaType: AVMediaTypeText]` to
`[subtitles loadCuesFromAsset: asset track: track]`.
Both calls return `NO` on failure and preserve the previous cues.
Explicit cues can also be loaded before attaching the output.

`setSuppressesPlayerRendering:YES` hides the output from the layer and
`subtitleStringsAtTime:` while keeping `stringsAtTime:` available.
Layer rendering requires Cairo. Optional PangoCairo adds automatic line
wrapping and text shaping. Raw video outputs always return clean frames.
The [AVPlayer example](Examples/AVPlayer/README.md) draws subtitles using
AppKit and works without Cairo.

### Recording and capture

`AVAudioRecorder` uses SDL2 to record a local float PCM WAV file.
`AVCaptureSession` accepts one SDL2 audio device input or X11 screen input.
Use a thread with an active run loop and stop recording to finalize the file.
The build detects X11 for screen capture and Cairo for caption rendering
through pkg-config. See [backend coverage](IMPLEMENTATION_STATUS.md#backend-coverage)
for supported formats, local aggregate downloads, and provider requirements.

Run `sh Tests/run-speech.sh` and `sh Tests/run-player.sh` after building
to test these paths with dummy and unavailable SDL devices.

## Player examples

See [Examples/README.md](Examples/README.md) for the AppKit video, MP3, and MIDI players,
build instructions, and GUI smoke tests.

## License

The library is licensed under LGPL version 2 or later. The applications in
`Examples/` are licensed under GPL version 3 or later. See
[LICENSE.md](LICENSE.md) for scope and links to the full license texts.
