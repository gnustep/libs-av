# Empty-class implementation audit

The audit found 159 empty class implementations, including two classes in
shared files: AVAudioNode in AVAudioEngine.m and AVAudioUnitEffect in
AVAudioUnit.m. All other source files are named after their classes.

All 159 entries have portable implementations. **P** includes local
processing, provider interfaces, configuration objects and result models.
It does not establish full Apple API coverage or availability of optional
libraries and hardware. The 82 classes that previously rejected construction
are listed in `Tests/portable-backends.txt`.

## Inventory

| Class | Status |
| --- | --- |
| AVAggregateAssetDownloadTask | P |
| AVAssetDownloadURLSession | P |
| AVAssetExportSession | P |
| AVAssetImageGenerator | P |
| AVAssetPlaybackAssistant | P |
| AVAssetReader | P |
| AVAssetReaderAudioMixOutput | P |
| AVAssetReaderOutput | P |
| AVAssetReaderOutputMetadataAdaptor | P |
| AVAssetReaderSampleReferenceOutput | P |
| AVAssetReaderTrackOutput | P |
| AVAssetReaderVideoCompositionOutput | P |
| AVAssetTrackGroup | P |
| AVAssetTrackSegment | P |
| AVAssetWriter | P |
| AVAssetWriterInput | P |
| AVAssetWriterInputGroup | P |
| AVAssetWriterInputMetadataAdaptor | P |
| AVAssetWriterInputPassDescription | P |
| AVAssetWriterInputPixelBufferAdaptor | P |
| AVAssetWriterInputTaggedPixelBufferGroupAdaptor | P |
| AVAsynchronousCIImageFilteringRequest | P |
| AVAudioApplication | P |
| AVAudioMix | P |
| AVAudioMixInputParameters | P |
| AVAudioNode | P |
| AVAudioRecorder | P |
| AVAudioRoutingArbiter | P |
| AVAudioSession | P |
| AVAudioUnitEffect | P |
| AVCameraCalibrationData | P |
| AVCaptureAudioDataOutput | P |
| AVCaptureAudioFileOutput | P |
| AVCaptureAudioPreviewOutput | P |
| AVCaptureAutoExposureBracketedStillImageSettings | P |
| AVCaptureBracketedStillImageSettings | P |
| AVCaptureConnection | P |
| AVCaptureControl | P |
| AVCaptureDataOutputSynchronizer | P |
| AVCaptureDeferredPhotoProxy | P |
| AVCaptureDepthDataOutput | P |
| AVCaptureDevice | P |
| AVCaptureDeviceDiscoverySession | P |
| AVCaptureDeviceFormat | P |
| AVCaptureDeviceInput | P |
| AVCaptureExternalDisplayConfiguration | P |
| AVCaptureExternalDisplayConfigurator | P |
| AVCaptureFileOutput | P |
| AVCaptureIndexPicker | P |
| AVCaptureInput | P |
| AVCaptureInputPort | P |
| AVCaptureManualExposureBracketedStillImageSettings | P |
| AVCaptureMetadataOutput | P |
| AVCaptureMovieFileOutput | P |
| AVCaptureMultiCamSession | P |
| AVCaptureOutput | P |
| AVCapturePhoto | P |
| AVCapturePhotoOutput | P |
| AVCapturePhotoOutputReadinessCoordinator | P |
| AVCapturePhotoSettings | P |
| AVCaptureResolvedPhotoSettings | P |
| AVCaptureScreenInput | P |
| AVCaptureSession | P |
| AVCaptureSlider | P |
| AVCaptureSpatialAudioMetadataSampleGenerator | P |
| AVCaptureStillImageOutput | P |
| AVCaptureSynchronizedData | P |
| AVCaptureSynchronizedDepthData | P |
| AVCaptureSynchronizedMetadataObjectData | P |
| AVCaptureSynchronizedSampleBufferData | P |
| AVCaptureSystemExposureBiasSlider | P |
| AVCaptureSystemZoomSlider | P |
| AVCaptureTimecodeGenerator | P |
| AVCaptureVideoDataOutput | P |
| AVCaptureVideoPreviewLayer | P |
| AVComposition | P |
| AVCompositionTrack | P |
| AVCompositionTrackSegment | P |
| AVContentKeyReportGroup | P |
| AVContentKeyRequest | P |
| AVContentKeyResponse | P |
| AVContentKeySession | P |
| AVContentKeySpecifier | P |
| AVContinuityDevice | P |
| AVDelegatingPlaybackCoordinator | P |
| AVDepthData | P |
| AVExternalStorageDevice | P |
| AVExternalStorageDeviceDiscoverySession | P |
| AVExternalSyncDevice | P |
| AVFragmentedAsset | P |
| AVFragmentedAssetMinder | P |
| AVFragmentedAssetTrack | P |
| AVFragmentedMovie | P |
| AVFragmentedMovieMinder | P |
| AVFragmentedMovieTrack | P |
| AVMediaDataStorage | P |
| AVMediaSelection | P |
| AVMediaSelectionGroup | P |
| AVMediaSelectionOption | P |
| AVMetadataBodyObject | P |
| AVMetadataCatBodyObject | P |
| AVMetadataDogBodyObject | P |
| AVMetadataFaceObject | P |
| AVMetadataHumanBodyObject | P |
| AVMetadataItemFilter | P |
| AVMetadataMachineReadableCodeObject | P |
| AVMetadataObject | P |
| AVMetadataSalientObject | P |
| AVMovie | P |
| AVMovieTrack | P |
| AVMutableAudioMix | P |
| AVMutableAudioMixInputParameters | P |
| AVMutableComposition | P |
| AVMutableCompositionTrack | P |
| AVMutableMetadataItem | P |
| AVMutableMovie | P |
| AVMutableMovieTrack | P |
| AVMutableTimedMetadataGroup | P |
| AVMutableVideoComposition | P |
| AVMutableVideoCompositionInstruction | P |
| AVMutableVideoCompositionLayerInstruction | P |
| AVOutputSettingsAssistant | P |
| AVPersistableContentKeyRequest | P |
| AVPlaybackCoordinationMedium | P |
| AVPlaybackCoordinator | P |
| AVPlayerItemLegibleOutput | P |
| AVPlayerItemMetadataCollector | P |
| AVPlayerItemMetadataOutput | P |
| AVPlayerItemOutput | P |
| AVPlayerItemRenderedLegibleOutput | P |
| AVPlayerItemSampleBufferOutput | P |
| AVPlayerItemTrack | P |
| AVPlayerItemVideoOutput | P |
| AVPlayerLayer | P |
| AVPlayerLooper | P |
| AVPlayerPlaybackCoordinator | P |
| AVPlayerVideoOutput | P |
| AVPortraitEffectsMatte | P |
| AVQueuePlayer | P |
| AVRenderedCaptionImage | P |
| AVSampleBufferAudioRenderer | P |
| AVSampleBufferDisplayLayer | P |
| AVSampleBufferGenerator | P |
| AVSampleBufferGeneratorBatch | P |
| AVSampleBufferRenderSynchronizer | P |
| AVSampleBufferRequest | P |
| AVSampleBufferVideoRenderer | P |
| AVSemanticSegmentationMatte | P |
| AVSpeechSynthesisProviderAudioUnit | P |
| AVSpeechSynthesisVoice | P |
| AVSpeechSynthesizer | P |
| AVSpeechUtterance | P |
| AVSynchronizedLayer | P |
| AVTimedMetadataGroup | P |
| AVVideoComposition | P |
| AVVideoCompositionCoreAnimationTool | P |
| AVVideoCompositionInstruction | P |
| AVVideoCompositionLayerInstruction | P |
| AVVideoOutputSpecification | P |

## Backend coverage

### Asset processing and downloads

- `AVAggregateAssetDownloadTask` copies a self-contained local asset once,
  preserving every embedded track. Its session validates selection ownership
  and reports each selection after committing the file. It shares the local
  task's progress, suspension, cancellation and error handling.
- `AVAssetPlaybackAssistant` reports playability and track media types.
  `AVOutputSettingsAssistant` provides MPEG-4 presets for H.264 and AAC.
  Presets describe settings. Encoder availability is checked by the writer.
- Reader outputs accept tracks from one asset. The audio mixer decodes float
  PCM, resamples multiple tracks to a common format (48 kHz stereo by default)
  and applies volume ramps. Video composition uses RGB24, render size,
  source timestamps, layer order and opacity ramps. Supply a common render
  size for tracks with different dimensions. The animation tool blends
  equal-size RGB frames. The filtering request accepts a caller's result
  or error. These paths do not execute Core Animation or Core Image.
- Sample references expose the source URL, compressed packets and demuxer
  offsets when available. The metadata adaptor reads ID3v2.4 events.
  Pixel adaptors accept GNUstep video samples. Tagged groups support one
  image per input and reject multiview groups.
- Fragment minders periodically reopen local files and refresh the original
  asset or movie. They do not edit fragments. Run the owning thread's run
  loop for automatic refresh or use `refresh` explicitly.

### Playback and rendering

- The looper maintains two replicas in an advancing queue. Keep it alive
  while looping. Playback coordinators distribute local rate and seek
  commands to participating players. Synchronized layers expose item time.
- Player layers and video outputs expose the latest decoded RGB sample.
  They do not create a native window or Core Animation layer. Item outputs
  read embedded plain-text, SubRip, WebVTT or MOV text cues and timed ID3
  synchronously when attached. Legible outputs also accept a specific text
  track or a local subtitle asset. Cairo composites multiline subtitles on
  player layer frames. Optional PangoCairo adds wrapping and shaping.
  Metadata collectors filter common metadata by key.
- Sample requests and batches use synchronous local FFmpeg decoding.
  Sample display and video renderers support immediate presentation or
  timestamp-based frame selection on the synchronizer's run loop. SDL2
  renders queued float PCM at its source rate. Synchronization supports
  audio pause and resume without audio time stretching or drift correction.
- The speech provider wraps the existing eSpeak NG voice and PCM APIs.
  It does not register an Audio Unit plug-in.

### Capture, audio and devices

- Use one SDL2 audio input or X11 screen input per capture session.
  An audio device input produces 48 kHz mono float PCM. The screen input
  uses the X screen index and produces RGB24. The session owner must run
  its run loop, stop capture before changing topology and release the
  session on the same thread. File outputs use FFmpeg for audio WAV or
  video-only MPEG-4. Audio preview uses SDL2. Photo, proxy, readiness,
  still-image and preview APIs use the latest supplied frame. Photo bytes
  are binary PPM. Photo delegate calls are synchronous.
- `AVAudioRecorder` writes float PCM WAV using SDL2's default capture device.
  `prepareToRecord` creates or replaces the destination. Stop finalizes
  the header. Audio session, application mute and routing arbitration are
  local to the process. They do not change operating-system privacy settings.
- Calibration, depth and matte classes process caller-supplied data.
  Depth uses native float samples and matte values use unsigned bytes.
  Synchronized outputs group matching timestamps. Timecode uses integer
  frame rates without drop-frame accounting. Spatial metadata records
  supplied channel positions. Sliders and pickers manage control values.
  Display configuration computes aspect-fit geometry for supplied modes.
  No physical camera controls, depth estimation, segmentation, spatial audio
  encoding or operating-system display mode changes are performed.
- Storage discovery inspects directories under common mount roots or
  caller-supplied roots. It does not verify that a volume is removable.
  External sync maps host seconds to a supplied reference time.
  Continuity devices group caller-supplied devices without network pairing
  or Apple Continuity discovery.

### Content keys

Content key sessions dispatch requests to an application delegate and track
responses, errors, cancellation and expiration. Response bytes are opaque.
Persistent conversion requires an object implementing `GSAVContentKeyProvider`
under the `GSAVContentKeyProvider` options key. There is no built-in FairPlay
license service, key validation, decryption or protected playback.

## Portable behavior and limitations

- AVAssetReader, AVAssetReaderOutput, AVAssetReaderTrackOutput,
  AVAssetWriter, AVAssetWriterInput, AVAssetWriterInputMetadataAdaptor
  FFmpeg local media I/O using GNUstep samples and timed metadata.
- AVAssetExportSession, AVAssetImageGenerator
  Limited synchronous export presets and RGB frame extraction through FFmpeg.
- AVPlayerItemVideoOutput
  Receives scheduled RGB frames from AVPlayer as GSAVSampleBuffer objects.

- AVAssetDownloadURLSession
  Local-file task factories and completion callbacks; HTTP/HLS unavailable.
- AVAssetTrackGroup
  Portable data model.
- AVAssetTrackSegment
  Portable data model.
- AVAssetWriterInputGroup
  Portable data model.
- AVAssetWriterInputPassDescription
  Empty pass description; multipass encoding unavailable.
- AVAudioMix
  Portable data model.
- AVAudioMixInputParameters
  Track settings and volume automation lookup.
- AVAudioNode
  Connected bus inspection, source callbacks, mixer gain, offline PCM
  rendering and SDL2 output through AVAudioEngine. All connected nodes
  share a planar float format. Stop the engine to change the graph.
- AVAudioUnitEffect
  Stateful EQ, delay and reverb, parameter trees, state restoration and
  bypass. Built-in units only. The MIDI instrument is a sine synthesizer.
- AVCaptureAudioDataOutput
  Latest native audio sample from a connected session.
- AVCaptureAutoExposureBracketedStillImageSettings
  Portable data model.
- AVCaptureBracketedStillImageSettings
  Bracket settings base.
- AVCaptureControl
  Control base model.
- AVCaptureDevice
  SDL audio device enumeration.
- AVCaptureDeviceDiscoverySession
  SDL audio discovery with no position or device-type filter.
- AVCaptureDeviceInput
  Audio input factory validates devices before capture.
- AVCaptureInput
  Capture input topology; no device ports.
- AVCaptureManualExposureBracketedStillImageSettings
  Portable data model.
- AVCaptureMetadataOutput
  Metadata type selection; detection unavailable.
- AVCaptureMultiCamSession
  Capture configuration; multi-camera support unavailable.
- AVCaptureOutput
  Connections to active screen or audio ports.
- AVCapturePhotoSettings
  Photo request settings; no camera capture.
- AVCaptureSession
  Run-loop delivery of screen frames or SDL audio.
- AVCaptureSynchronizedData
  Portable state and accessors.
- AVCaptureSynchronizedMetadataObjectData
  Portable state and accessors.
- AVCaptureVideoDataOutput
  Latest native RGB sample from a connected session.
- AVComposition
  Composition asset container.
- AVCompositionTrack
  Composition track/segment container.
- AVCompositionTrackSegment
  Portable data model.
- AVContentKeySpecifier
  Portable state and accessors.
- AVFragmentedAsset
  File-backed inspection. Refreshing the asset replaces its track list.
- AVFragmentedAssetTrack
  File-backed inspection. Refreshing the asset replaces its track list.
- AVFragmentedMovie
  Inherited movie/track model; fragment mutation unavailable.
- AVFragmentedMovieTrack
  Inherited movie/track model; fragment mutation unavailable.
- AVMediaDataStorage
  Portable state and accessors.
- AVMediaSelection
  Automatic/default option selection; retains asset under manual memory
  management.
- AVMediaSelectionGroup
  Option grouping, property-list lookup, locale/characteristic filters.
- AVMediaSelectionOption
  Portable data model.
- AVMetadataBodyObject
  Body result identity; detection unavailable.
- AVMetadataCatBodyObject
  Body result identity; detection unavailable.
- AVMetadataDogBodyObject
  Body result identity; detection unavailable.
- AVMetadataFaceObject
  Face result model; detection unavailable.
- AVMetadataHumanBodyObject
  Body result identity; detection unavailable.
- AVMetadataItemFilter
  Sharing filter descriptor; filtering integration pending.
- AVMetadataMachineReadableCodeObject
  Code result model; scanning unavailable.
- AVMetadataObject
  Metadata result model; no detection backend.
- AVMetadataSalientObject
  Saliency result model; detection unavailable.
- AVMovie
  File-backed movie inspection through AVURLAsset.
- AVMovieTrack
  Inherited movie/track model; fragment mutation unavailable.
- AVMutableAudioMix
  Portable data model.
- AVMutableAudioMixInputParameters
  Volume steps and ramps; later assignments override earlier overlaps.
- AVMutableComposition
  Track insertion/removal with unique track IDs.
- AVMutableCompositionTrack
  Editable segment list; media splicing unavailable.
- AVMutableMetadataItem
  Portable data model.
- AVMutableMovie
  Movie storage configuration; movie writing unavailable.
- AVMutableMovieTrack
  Track storage configuration; encoded media editing unavailable.
- AVMutableTimedMetadataGroup
  Portable data model.
- AVMutableVideoComposition
  Editable description used by the RGB compositor.
- AVMutableVideoCompositionInstruction
  Editable time range and layers used by the RGB compositor.
- AVPlayerItemOutput
  Rendering suppression; unattached clock returns invalid time.
- AVPlayerItemTrack
  Track state; no decoded frame-rate reporting.
- AVQueuePlayer
  Queue operations and item-end transitions; playback uses AVPlayer.
- AVSpeechSynthesisVoice
  Discovers eSpeak NG voices when the runtime and data are installed.
- AVSpeechSynthesizer
  Queued offline speech, SDL2 playback, PCM callbacks and word events.
  Personal voices, SSML and custom provider audio units are unavailable.
- AVSpeechUtterance
  Portable state and accessors.
- AVTimedMetadataGroup
  Portable data model.
- AVVideoComposition
  Render size and instructions for the RGB compositor.
- AVVideoCompositionInstruction
  Timed layer selection for the RGB compositor.

## Download tasks

AVAssetDownloadTask was implemented immediately before this audit and is
not one of the 159 entries. It subclasses NSURLSessionTask and supports
asynchronous local-file copies, nested suspension, cancellation, byte
progress, and failure reporting. It stages output beside the destination
and never intentionally overwrites an existing destination. The session
queues completion/invalidation callbacks and retains active tasks.

HTTP/HLS transfers, persistent background sessions, alternate selections,
DRM, and decoded playable time ranges are unavailable. Unsupported URLs
finish with NSURLErrorUnsupportedURL. loadedTimeRanges stays empty because
byte counts do not establish playable media time ranges. Configuration
factories return nil for selection-specific or interstitial transfers.
Download task/session support requires GNUstep Base built with NSURLSession.

## Validation

Run `sh Tests/run-all.sh` to build the local framework, audit for empty
implementations, and test cache inspection, download configuration, download
tasks, session callbacks, portable collections and backend construction.
With FFmpeg and SDL2 the suite exercises local media, dummy audio capture
and playback. Xvfb enables screen tests and Cairo enables caption checks.
Run `sh Tests/run-codec-backend.sh` separately for codec and ID3 round trips.
Tests link the framework in this checkout, not an installed copy.
