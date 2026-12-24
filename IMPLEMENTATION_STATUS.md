# Empty-class implementation audit

The audit found 159 empty class implementations, including two classes in
shared files: AVAudioNode in AVAudioEngine.m and AVAudioUnitEffect in
AVAudioUnit.m. All other source files are named after their classes.

The agreed scope is functional portable behavior, with explicit unsupported
results where a backend is unavailable. This is a compatibility baseline,
not full Apple API coverage. No hardware, DRM, rendering, or network HLS
capability is claimed by providing a class or its configuration accessors.

- **P**: portable behavior, inherited behavior, configuration, or result model.
  See the per-class details below for limits.
- **U**: backend unavailable. Direct construction raises
  NSInternalInconsistencyException with a descriptive backend error. Exposed
  error-taking factories instead return nil and an AVFoundationErrorDomain
  error, code AVErrorOperationNotSupportedForAsset. Capability lists are
  empty and nullable factories return nil.

There are 77 P entries and 82 U entries. A nonempty implementation does not
by itself establish complete API support. Existing nonempty classes can
still contain stubs; this inventory covers the initially empty classes.

## Inventory

| Class | Status |
| --- | --- |
| AVAggregateAssetDownloadTask | U |
| AVAssetDownloadURLSession | P |
| AVAssetExportSession | P |
| AVAssetImageGenerator | P |
| AVAssetPlaybackAssistant | U |
| AVAssetReader | P |
| AVAssetReaderAudioMixOutput | U |
| AVAssetReaderOutput | P |
| AVAssetReaderOutputMetadataAdaptor | U |
| AVAssetReaderSampleReferenceOutput | U |
| AVAssetReaderTrackOutput | P |
| AVAssetReaderVideoCompositionOutput | U |
| AVAssetTrackGroup | P |
| AVAssetTrackSegment | P |
| AVAssetWriter | P |
| AVAssetWriterInput | P |
| AVAssetWriterInputGroup | P |
| AVAssetWriterInputMetadataAdaptor | P |
| AVAssetWriterInputPassDescription | P |
| AVAssetWriterInputPixelBufferAdaptor | U |
| AVAssetWriterInputTaggedPixelBufferGroupAdaptor | U |
| AVAsynchronousCIImageFilteringRequest | U |
| AVAudioApplication | U |
| AVAudioMix | P |
| AVAudioMixInputParameters | P |
| AVAudioNode | P |
| AVAudioRecorder | U |
| AVAudioRoutingArbiter | U |
| AVAudioSession | U |
| AVAudioUnitEffect | P |
| AVCameraCalibrationData | U |
| AVCaptureAudioDataOutput | P |
| AVCaptureAudioFileOutput | U |
| AVCaptureAudioPreviewOutput | U |
| AVCaptureAutoExposureBracketedStillImageSettings | P |
| AVCaptureBracketedStillImageSettings | P |
| AVCaptureConnection | U |
| AVCaptureControl | P |
| AVCaptureDataOutputSynchronizer | U |
| AVCaptureDeferredPhotoProxy | U |
| AVCaptureDepthDataOutput | U |
| AVCaptureDevice | P |
| AVCaptureDeviceDiscoverySession | P |
| AVCaptureDeviceFormat | U |
| AVCaptureDeviceInput | P |
| AVCaptureExternalDisplayConfiguration | U |
| AVCaptureExternalDisplayConfigurator | U |
| AVCaptureFileOutput | U |
| AVCaptureIndexPicker | U |
| AVCaptureInput | P |
| AVCaptureInputPort | U |
| AVCaptureManualExposureBracketedStillImageSettings | P |
| AVCaptureMetadataOutput | P |
| AVCaptureMovieFileOutput | U |
| AVCaptureMultiCamSession | P |
| AVCaptureOutput | P |
| AVCapturePhoto | U |
| AVCapturePhotoOutput | U |
| AVCapturePhotoOutputReadinessCoordinator | U |
| AVCapturePhotoSettings | P |
| AVCaptureResolvedPhotoSettings | U |
| AVCaptureScreenInput | U |
| AVCaptureSession | P |
| AVCaptureSlider | U |
| AVCaptureSpatialAudioMetadataSampleGenerator | U |
| AVCaptureStillImageOutput | U |
| AVCaptureSynchronizedData | P |
| AVCaptureSynchronizedDepthData | U |
| AVCaptureSynchronizedMetadataObjectData | P |
| AVCaptureSynchronizedSampleBufferData | U |
| AVCaptureSystemExposureBiasSlider | U |
| AVCaptureSystemZoomSlider | U |
| AVCaptureTimecodeGenerator | U |
| AVCaptureVideoDataOutput | P |
| AVCaptureVideoPreviewLayer | U |
| AVComposition | P |
| AVCompositionTrack | P |
| AVCompositionTrackSegment | P |
| AVContentKeyReportGroup | U |
| AVContentKeyRequest | U |
| AVContentKeyResponse | U |
| AVContentKeySession | U |
| AVContentKeySpecifier | P |
| AVContinuityDevice | U |
| AVDelegatingPlaybackCoordinator | U |
| AVDepthData | U |
| AVExternalStorageDevice | U |
| AVExternalStorageDeviceDiscoverySession | U |
| AVExternalSyncDevice | U |
| AVFragmentedAsset | P |
| AVFragmentedAssetMinder | U |
| AVFragmentedAssetTrack | P |
| AVFragmentedMovie | P |
| AVFragmentedMovieMinder | U |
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
| AVMutableVideoCompositionLayerInstruction | U |
| AVOutputSettingsAssistant | U |
| AVPersistableContentKeyRequest | U |
| AVPlaybackCoordinationMedium | U |
| AVPlaybackCoordinator | U |
| AVPlayerItemLegibleOutput | U |
| AVPlayerItemMetadataCollector | U |
| AVPlayerItemMetadataOutput | U |
| AVPlayerItemOutput | P |
| AVPlayerItemRenderedLegibleOutput | U |
| AVPlayerItemSampleBufferOutput | U |
| AVPlayerItemTrack | P |
| AVPlayerItemVideoOutput | P |
| AVPlayerLayer | U |
| AVPlayerLooper | U |
| AVPlayerPlaybackCoordinator | U |
| AVPlayerVideoOutput | U |
| AVPortraitEffectsMatte | U |
| AVQueuePlayer | P |
| AVRenderedCaptionImage | U |
| AVSampleBufferAudioRenderer | U |
| AVSampleBufferDisplayLayer | U |
| AVSampleBufferGenerator | U |
| AVSampleBufferGeneratorBatch | U |
| AVSampleBufferRenderSynchronizer | U |
| AVSampleBufferRequest | U |
| AVSampleBufferVideoRenderer | U |
| AVSemanticSegmentationMatte | U |
| AVSpeechSynthesisProviderAudioUnit | U |
| AVSpeechSynthesisVoice | P |
| AVSpeechSynthesizer | P |
| AVSpeechUtterance | P |
| AVSynchronizedLayer | U |
| AVTimedMetadataGroup | P |
| AVVideoComposition | P |
| AVVideoCompositionCoreAnimationTool | U |
| AVVideoCompositionInstruction | P |
| AVVideoCompositionLayerInstruction | U |
| AVVideoOutputSpecification | U |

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
  Output settings; capture unavailable.
- AVCaptureAutoExposureBracketedStillImageSettings
  Portable data model.
- AVCaptureBracketedStillImageSettings
  Bracket settings base.
- AVCaptureControl
  Control base model.
- AVCaptureDevice
  No devices advertised without a capture backend.
- AVCaptureDeviceDiscoverySession
  Discovery returns no devices without a capture backend.
- AVCaptureDeviceInput
  Device-input factory returns an unsupported NSError.
- AVCaptureInput
  Capture input topology; no device ports.
- AVCaptureManualExposureBracketedStillImageSettings
  Portable data model.
- AVCaptureMetadataOutput
  Metadata type selection; detection unavailable.
- AVCaptureMultiCamSession
  Capture configuration; multi-camera support unavailable.
- AVCaptureOutput
  Output connection topology; no capture backend.
- AVCapturePhotoSettings
  Photo request settings; no camera capture.
- AVCaptureSession
  Input/output configuration; starting capture reports unsupported.
- AVCaptureSynchronizedData
  Portable state and accessors.
- AVCaptureSynchronizedMetadataObjectData
  Portable state and accessors.
- AVCaptureVideoDataOutput
  Output settings; capture unavailable.
- AVComposition
  Composition asset container.
- AVCompositionTrack
  Composition track/segment container.
- AVCompositionTrackSegment
  Portable data model.
- AVContentKeySpecifier
  Portable state and accessors.
- AVFragmentedAsset
  Inherits asset inspection; fragment updates unavailable.
- AVFragmentedAssetTrack
  Inherits asset inspection; fragment updates unavailable.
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
  Editable video composition description; rendering unavailable.
- AVMutableVideoCompositionInstruction
  Editable instruction time range and layers; rendering unavailable.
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
  Video composition description; rendering unavailable.
- AVVideoCompositionInstruction
  Video instruction description; rendering unavailable.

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
tasks, session callbacks, portable collections, and unavailable backends.
Tests link the framework in this checkout, not an installed copy.
