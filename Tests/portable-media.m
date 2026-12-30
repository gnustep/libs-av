/* SPDX-License-Identifier: LGPL-2.0-or-later */
#import <AVFoundation/AVFoundation.h>
#include <assert.h>

static void
testReader(AVAsset *asset, NSURL *directory)
{
  NSArray *videos = [asset tracksWithMediaType: AVMediaTypeVideo];
  NSArray *audios = [asset tracksWithMediaType: AVMediaTypeAudio];
  assert([videos count] == 2 && [audios count] == 2);
  AVAssetReader *reader = [AVAssetReader assetReaderWithAsset: asset error: NULL];
  AVAssetReaderAudioMixOutput *audio =
    [AVAssetReaderAudioMixOutput assetReaderAudioMixOutputWithAudioTracks: audios
                                                            audioSettings: nil];
  AVAssetReaderVideoCompositionOutput *video =
    [AVAssetReaderVideoCompositionOutput
      assetReaderVideoCompositionOutputWithVideoTracks: videos
                                         videoSettings: nil];
  AVMutableVideoCompositionLayerInstruction *top =
    [AVMutableVideoCompositionLayerInstruction
      videoCompositionLayerInstructionWithAssetTrack: [videos firstObject]];
  [top setOpacity: 0.5 atTime: kCMTimeZero];
  AVVideoCompositionLayerInstruction *bottom = [AVVideoCompositionLayerInstruction
    videoCompositionLayerInstructionWithAssetTrack: [videos lastObject]];
  AVMutableVideoCompositionInstruction *instruction =
    [AVMutableVideoCompositionInstruction videoCompositionInstruction];
  [instruction setTimeRange: CMTimeRangeMake(kCMTimeZero, CMTimeMake(1, 1))];
  [instruction setLayerInstructions: [NSArray arrayWithObjects: top, bottom, nil]];
  AVMutableVideoComposition *composition =
    [AVMutableVideoComposition videoComposition];
  [composition setInstructions: [NSArray arrayWithObject: instruction]];
  [video setVideoComposition: composition];
  [reader addOutput: audio];
  [reader addOutput: video];
  assert([reader startReading]);
  GSAVSampleBuffer *sample;
  int frames = 0;
  while ((sample = [audio copyNextSampleBuffer]))
    {
      assert([sample sampleRate] == 48000 && [sample channelCount] == 2);
      frames += [sample numberOfSamples];
      RELEASE(sample);
    }
  if (frames != 48000)
    NSLog(@"frames %d error %@", frames, [reader error]);
  assert(frames == 48000);
  NSURL *url = [directory URLByAppendingPathComponent: @"movie.mp4"];
  AVCaptureMovieFileOutput *movie = AUTORELEASE([AVCaptureMovieFileOutput new]);
  [movie startRecordingToOutputFileURL: url recordingDelegate: nil];
  while ((sample = [video copyNextSampleBuffer]))
    {
      const unsigned char *p = [[sample data] bytes];
      assert(p[0] > 120 && p[0] < 135 && p[1] < 5 && p[2] > 120 && p[2] < 135);
      assert([movie appendSampleBuffer: sample]);
      RELEASE(sample);
    }
  [movie stopRecording];
  assert([movie recordedFrameCount] == 10 && ![movie error]);
  assert([[AVAsset assetWithURL: url] isPlayable]);
  assert([reader status] == AVAssetReaderStatusCompleted);
  AVSampleBufferGenerator *generator
    = AUTORELEASE([[AVSampleBufferGenerator alloc] initWithAsset: asset
                                                        timebase: nil]);
  AVSampleBufferGeneratorBatch *batch = [generator makeBatch];
  [batch addRequest: AUTORELEASE([[AVSampleBufferRequest alloc]
                      initWithTrack: [videos firstObject]])];
  NSArray *samples = [batch generateWithError: NULL];
  assert([samples count] == 1);
  NSURL *taggedURL = [directory URLByAppendingPathComponent: @"tagged.mp4"];
  AVAssetWriter *writer = [AVAssetWriter assetWriterWithURL: taggedURL
    fileType: AVFileTypeMPEG4 error: NULL];
  AVAssetWriterInput *input = [AVAssetWriterInput
    assetWriterInputWithMediaType: AVMediaTypeVideo
    outputSettings: [movie settingsForSample: [samples firstObject]]];
  [writer addInput: input];
  assert([writer startWriting]);
  [writer startSessionAtSourceTime: kCMTimeZero];
  AVAssetWriterInputTaggedPixelBufferGroupAdaptor *adaptor =
    [AVAssetWriterInputTaggedPixelBufferGroupAdaptor
      assetWriterInputTaggedPixelBufferGroupAdaptorWithAssetWriterInput: input
      sourcePixelBufferAttributes: nil];
  NSDictionary *group = [NSDictionary dictionaryWithObject: [samples firstObject]
    forKey: @"main"];
  assert(![adaptor appendTaggedPixelBufferGroup: nil withPresentationTime: kCMTimeZero]);
  assert([adaptor appendTaggedPixelBufferGroup: group withPresentationTime: kCMTimeZero]);
  assert([adaptor appendTaggedPixelBufferGroup: group
    withPresentationTime: CMTimeMake(1, 10)]);
  [input markAsFinished];
  assert([writer finishWriting]);
  assert([[AVAsset assetWithURL: taggedURL] isPlayable]);

  AVSampleBufferDisplayLayer *layer
    = AUTORELEASE([AVSampleBufferDisplayLayer new]);
  AVSampleBufferRenderSynchronizer *sync
    = AUTORELEASE([AVSampleBufferRenderSynchronizer new]);
  [sync addRenderer: layer];
  assert([layer enqueueSampleBuffer: [samples firstObject]]);
  [sync setRate: 0 time: CMTimeMake(1, 2)];
  assert([layer displayedSampleBuffer] == [samples firstObject]);
  [layer flush];
  assert(![layer displayedSampleBuffer]);
}

static void
testRecording(NSURL *directory)
{
  NSURL *url = [directory URLByAppendingPathComponent: @"capture.wav"];
  AVAudioRecorder *r = [[AVAudioRecorder alloc] initWithURL: url
                                                   settings: nil
                                                      error: NULL];
  assert(r && [r record]);
  [NSThread sleepForTimeInterval: 0.15];
  [r pause];
  double t = [r currentTime];
  assert(t > 0 && ![r isRecording]);
  assert([r record]);
  [NSThread sleepForTimeInterval: 0.1];
  [r stop];
  assert([r currentTime] > t);
  AVAudioFile *file = [[AVAudioFile alloc] initForReading: url error: NULL];
  assert([file length] > 0);
  RELEASE(file);
  RELEASE(r);
}

static void
testAudioCapture(NSURL *directory)
{
  AVCaptureDevice *device =
    [AVCaptureDevice defaultDeviceWithMediaType: AVMediaTypeAudio];
  assert(device);
  AVCaptureSession *session = [AVCaptureSession new];
  AVCaptureAudioFileOutput *output = AUTORELEASE([AVCaptureAudioFileOutput new]);
  [session addInput: [AVCaptureDeviceInput deviceInputWithDevice: device
                                                          error: NULL]];
  [session addOutput: output];
  AVCaptureAudioDataOutput *data = AUTORELEASE([AVCaptureAudioDataOutput new]);
  [session addOutput: data];
  NSURL *url = [directory URLByAppendingPathComponent: @"audio.wav"];
  [output startRecordingToOutputFileURL: url recordingDelegate: nil];
  [session startRunning];
  [[NSRunLoop currentRunLoop]
    runUntilDate: [NSDate dateWithTimeIntervalSinceNow: 0.2]];
  [session stopRunning];
  assert([[data latestSampleBuffer] sampleRate] == 48000);
  assert([output recordedFrameCount] > 0 && ![output error]);
  assert([[AVAsset assetWithURL: url] isPlayable]);
  RELEASE(session);
}

static void
testScreen(void)
{
  AVCaptureSession *session = [AVCaptureSession new];
  AVCapturePhotoOutput *out = AUTORELEASE([AVCapturePhotoOutput new]);
  [session addInput: AUTORELEASE([AVCaptureScreenInput new])];
  [session addOutput: out];
  [session startRunning];
  assert([session isRunning] &&
         [[out connectionWithMediaType: AVMediaTypeVideo] isActive]);
  AVCapturePhoto *photo =
    [out photoWithSettings: [AVCapturePhotoSettings photoSettings]];
  assert([[photo pixelBuffer] width] == 160 &&
         [[photo fileDataRepresentation] length] > 160 * 120 * 3);
  [session stopRunning];
  assert(![session isRunning]);
  RELEASE(session);
}

static void
testPlayback(AVAsset *asset, NSURL *dir)
{
  AVQueuePlayer *player = [AVQueuePlayer queuePlayerWithItems: nil];
  AVPlayerLooper *looper = [AVPlayerLooper
    playerLooperWithPlayer: player
              templateItem: [AVPlayerItem playerItemWithAsset: asset]];
  assert([[player items] count] == 2);
  [player play];
  NSDate *deadline = [NSDate dateWithTimeIntervalSinceNow: 4];
  while ([looper loopCount] == 0 && [deadline timeIntervalSinceNow] > 0)
    [[NSRunLoop currentRunLoop] runUntilDate: [NSDate dateWithTimeIntervalSinceNow: 0.02]];
  [player pause];
  assert([looper loopCount] == 1 && [[player items] count] == 2);
  [looper disableLooping];
  assert([[player items] count] == 1);
  AVPlayerItemLegibleOutput *text = AUTORELEASE([AVPlayerItemLegibleOutput new]);
  [[player currentItem] addOutput: text];
  assert(
    [[[text stringsAtTime: CMTimeMake(1, 2)] firstObject] isEqual: @"Caption"]);
  assert(![[text stringsAtTime: kCMTimeZero] count]);
  AVPlayerLayer *layer = [AVPlayerLayer playerLayerWithPlayer: player];
  [player play];
  [[NSRunLoop currentRunLoop]
    runUntilDate: [NSDate dateWithTimeIntervalSinceNow: 0.25]];
  assert([layer isReadyForDisplay]);
  [player pause];
  AVPlayerItem *item = [player currentItem];
  AVPlayerItemVideoOutput *raw = AUTORELEASE([AVPlayerItemVideoOutput new]);
  [item addOutput: raw];
  CMTime middle = CMTimeMake(1, 2);
  [player seekToTime: middle];
  GSAVSampleBuffer *shown = [layer copyCurrentSampleBuffer];
  assert(shown && [[item subtitleStringsAtTime: middle] count] == 1);
  [text setSuppressesPlayerRendering: YES];
  assert(![[item subtitleStringsAtTime: middle] count]);
  assert([[text stringsAtTime: middle] count] == 1);
  GSAVSampleBuffer *hidden = [layer copyCurrentSampleBuffer];
  assert(hidden && [hidden width] == [shown width]);
  GSAVSampleBuffer *original = [raw copySampleBufferForItemTime: middle
                                             itemTimeForDisplay: NULL];
  assert([[original data] isEqual: [hidden data]]);
  assert(CMTimeGetSeconds([original presentationTimeStamp])
         == CMTimeGetSeconds([shown presentationTimeStamp]));
  if (getenv("TEST_CAPTIONS"))
    assert(![[shown data] isEqual: [hidden data]]);
  else
    assert([[shown data] isEqual: [hidden data]]);
  RELEASE(original);
  [item removeOutput: raw];
  RELEASE(shown);
  RELEASE(hidden);
  [text setSuppressesPlayerRendering: NO];
  [player seekToTime: kCMTimeZero];
  assert(![[item subtitleStringsAtTime: [player currentTime]] count]);
  [item removeOutput: text];
  AVPlayerItem *silent = [AVPlayerItem playerItemWithURL:
    [dir URLByAppendingPathComponent: @"movie.mp4"]];
  [silent addOutput: text];
  assert(![[text cues] count]);
  [silent removeOutput: text];
  [item addOutput: text];
  NSArray *tracks = [asset tracksWithMediaType: AVMediaTypeText];
  assert([tracks count] == 2);
  assert([text loadCuesFromAsset: asset track: [tracks lastObject]]);
  assert([[[item subtitleStringsAtTime: middle] firstObject] isEqual: @"Overlap"]);
  [item removeOutput: text];
  assert(![[item subtitleStringsAtTime: middle] count]);

  AVAsset *sidecar = [AVAsset assetWithURL: [dir URLByAppendingPathComponent: @"sub.vtt"]];
  assert([text loadCuesFromAsset: sidecar]);
  assert(![text loadCuesFromAsset: sidecar track: [tracks firstObject]]);
  [item addOutput: text];
  assert([[[text stringsAtTime: CMTimeMake(1, 10)] firstObject]
    isEqual: @"Café\nLine two"]);
  assert([[text stringsAtTime: CMTimeMake(2, 10)] count] == 2);
  assert([[text stringsAtTime: CMTimeMake(3, 10)] count] == 1);
  assert(![[text stringsAtTime: CMTimeMake(7, 10)] count]);
  assert(![[text stringsAtTime: kCMTimeInvalid] count]);
  [layer setPlayer: nil];

  AVPlayerItem *captioned = [AVPlayerItem playerItemWithURL:
    [dir URLByAppendingPathComponent: @"cc.mov"]];
  [captioned addOutput: AUTORELEASE([AVPlayerItemLegibleOutput new])];
  assert(![[captioned subtitleStringsAtTime: CMTimeMake(999, 1000)] count]);
  assert([[[captioned subtitleStringsAtTime: CMTimeMake(1, 1)] firstObject]
    isEqual: @"HI"]);
  assert([[[captioned subtitleStringsAtTime: CMTimeMake(2999, 1000)] firstObject]
    isEqual: @"HI"]);
  assert(![[captioned subtitleStringsAtTime: CMTimeMake(3, 1)] count]);
}

int
main(int argc, char **argv)
{
  CREATE_AUTORELEASE_POOL(pool);
  NSURL *dir = [NSURL fileURLWithPath: [NSString stringWithUTF8String: argv[1]]
                          isDirectory: YES];
  AVAsset *asset =
    [AVAsset assetWithURL: [dir URLByAppendingPathComponent: @"input.mkv"]];
  testReader(asset, dir);
  testRecording(dir);
  testAudioCapture(dir);
  if (argc == 3)
    testScreen();
  if (getenv("TEST_CAPTIONS"))
    {
      AVRenderedCaptionImage *caption = [[AVRenderedCaptionImage alloc]
        initWithText: @"Test"
           timeRange: CMTimeRangeMake(kCMTimeZero, CMTimeMake(1, 1))];
      assert([[caption image] width] > 0);
      RELEASE(caption);
    }
  testPlayback(asset, dir);
  NSLog(
    @"PASS: multi-track reader, capture, sample buffers, looping and display");
  RELEASE(pool);
  return 0;
}
