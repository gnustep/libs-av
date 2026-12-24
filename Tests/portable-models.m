/* Copyright (C) 2026 Free Software Foundation, Inc.

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <Foundation/Foundation.h>
#import <AVFoundation/AVFoundation.h>
#include <assert.h>

static void
testMetadata(void)
{
  AVMutableMetadataItem *item;
  AVMutableTimedMetadataGroup *group;
  AVTimedMetadataGroup *copy;
  AVMutableTimedMetadataGroup *mutableCopy;
  NSMutableArray *items;
  NSMutableString *value;
  CMTimeRange range;

  item = [AVMutableMetadataItem metadataItem];
  value = [NSMutableString stringWithString: @"Title"];
  [item setValue: value];
  [value appendString: @" changed"];
  assert([[item stringValue] isEqual: @"Title"]);
  items = [NSMutableArray arrayWithObject: item];
  range = CMTimeRangeMake(CMTimeMake(1, 1), CMTimeMake(2, 1));
  group = [[AVMutableTimedMetadataGroup alloc] initWithItems: items
    timeRange: range];
  [items removeAllObjects];
  assert([[group items] count] == 1);
  copy = [group copy];
  mutableCopy = [group mutableCopy];
  [group setItems: [NSArray array]];
  [group setTimeRange: kCMTimeRangeZero];
  assert([[copy items] count] == 1);
  assert([copy timeRange].start.value == 1);
  assert([[mutableCopy items] count] == 1);
  [mutableCopy setItems: [NSArray array]];
  assert([[copy items] count] == 1);
  RELEASE(mutableCopy);
  RELEASE(copy);
  RELEASE(group);
}

static void
testCompositionAndAudio(void)
{
  AVMutableComposition *composition;
  AVMutableCompositionTrack *track;
  AVCompositionTrackSegment *segment;
  AVMutableAudioMixInputParameters *parameters;
  AVAudioMixInputParameters *copy;
  AVMutableAudioMix *mix;
  AVAudioMix *mixCopy;
  CMTimeRange range;
  float start;
  float end;

  composition = [AVMutableComposition composition];
  track = [composition addMutableTrackWithMediaType: AVMediaTypeAudio
    preferredTrackID: 1];
  assert(track != nil);
  assert([composition addMutableTrackWithMediaType: AVMediaTypeAudio
    preferredTrackID: 1] == nil);
  assert([[[composition addMutableTrackWithMediaType: AVMediaTypeVideo
    preferredTrackID: 0] mediaType] isEqual: AVMediaTypeVideo]);
  assert([[composition tracks] count] == 2);
  range = CMTimeRangeMake(CMTimeMake(2, 1), CMTimeMake(4, 1));
  segment = [AVCompositionTrackSegment compositionTrackSegmentWithTimeRange:
    range];
  assert([segment isEmpty]);
  assert([segment timeMapping].target.duration.value == 4);
  [track setSegments: [NSArray arrayWithObject: segment]];
  assert([[track segments] count] == 1);
  parameters = [AVMutableAudioMixInputParameters
    audioMixInputParametersWithTrack: track];
  assert([parameters trackID] == [track trackID]);
  [parameters setVolumeRampFromStartVolume: 0 toEndVolume: 1 timeRange: range];
  assert(![parameters getVolumeRampForTime: kCMTimeZero startVolume: NULL
    endVolume: NULL timeRange: NULL]);
  assert([parameters getVolumeRampForTime: CMTimeMake(3, 1) startVolume: &start
    endVolume: &end timeRange: &range]);
  assert(start == 0 && end == 1);
  copy = [parameters copy];
  [parameters setVolume: 0.5f atTime: CMTimeMake(3, 1)];
  assert([parameters getVolumeRampForTime: CMTimeMake(4, 1) startVolume: &start
    endVolume: &end timeRange: NULL]);
  assert(start == 0.5f && end == 0.5f);
  assert([copy getVolumeRampForTime: CMTimeMake(4, 1) startVolume: &start
    endVolume: &end timeRange: NULL]);
  assert(start == 0 && end == 1);
  mix = [AVMutableAudioMix audioMix];
  [mix setInputParameters: [NSArray arrayWithObject: parameters]];
  mixCopy = [mix copy];
  [mix setInputParameters: [NSArray array]];
  assert([[mixCopy inputParameters] count] == 1);
  [composition removeTrack: track];
  assert([[composition tracks] count] == 1);
  RELEASE(copy);
  RELEASE(mixCopy);
}

static void
testMediaSelection(void)
{
  AVMediaSelectionOption *english;
  AVMediaSelectionOption *french;
  AVMediaSelectionGroup *group;
  AVMediaSelection *selection;
  NSMutableArray *options;

  english = [[AVMediaSelectionOption alloc] initWithMediaType: AVMediaTypeAudio
    languageTag: @"en" displayName: @"English" playable: YES
    mediaCharacteristics: [NSArray arrayWithObject: @"audible"]];
  french = [[AVMediaSelectionOption alloc] initWithMediaType: AVMediaTypeAudio
    languageTag: @"fr" displayName: @"French" playable: NO
    mediaCharacteristics: [NSArray arrayWithObject: @"audible"]];
  options = [NSMutableArray arrayWithObjects: english, french, nil];
  group = [[AVMediaSelectionGroup alloc] initWithOptions: options
    defaultOption: english allowsEmptySelection: NO];
  [options removeAllObjects];
  assert([[group options] count] == 2);
  assert([group mediaSelectionOptionWithPropertyList: [french propertyList]]
    == french);
  assert([[AVMediaSelectionGroup playableMediaSelectionOptionsFromArray:
    [group options]] count] == 1);
  assert([[AVMediaSelectionGroup mediaSelectionOptionsFromArray: [group options]
    withMediaCharacteristics: [NSArray arrayWithObject: @"audible"]] count]
    == 2);
  assert([[AVMediaSelectionGroup mediaSelectionOptionsFromArray: [group options]
    withoutMediaCharacteristics: [NSArray arrayWithObject: @"audible"]]
      count] == 0);
  selection = [[AVMediaSelection alloc] init];
  assert([selection selectedMediaOptionInMediaSelectionGroup: group]
    == english);
  RELEASE(selection);
  RELEASE(group);
  RELEASE(english);
  RELEASE(french);
}

static void
testQueueAndCapture(void)
{
  AVPlayerItem *first;
  AVPlayerItem *second;
  AVQueuePlayer *queue;
  AVCaptureSession *session;
  AVCaptureInput *input;
  AVCaptureOutput *output;
  NSError *error;
  BOOL raised;

  first = [AVPlayerItem playerItemWithURL:
    [NSURL URLWithString: @"https://example.invalid/first.mp4"]];
  second = [AVPlayerItem playerItemWithURL:
    [NSURL URLWithString: @"https://example.invalid/second.mp4"]];
  queue = [AVQueuePlayer queuePlayerWithItems:
    [NSArray arrayWithObjects: first, second, nil]];
  assert([queue currentItem] == first);
  assert(![queue canInsertItem: first afterItem: nil]);
  /* Remote media is unsupported. Exercise paused queue transitions here. */
  [[NSNotificationCenter defaultCenter]
    postNotificationName: AVPlayerItemDidPlayToEndTimeNotification
    object: first];
  assert([queue currentItem] == second);
  assert([queue rate] == 0);
  [queue removeItem: second];
  assert([queue currentItem] == nil && [[queue items] count] == 0);
  [queue replaceCurrentItemWithPlayerItem: first];
  assert([queue currentItem] == first && [[queue items] count] == 1);
  [queue removeAllItems];

  session = [[AVCaptureSession alloc] init];
  input = [[AVCaptureInput alloc] init];
  output = [[AVCaptureVideoDataOutput alloc] init];
  [session beginConfiguration];
  [session addInput: input];
  [session addOutput: output];
  [session commitConfiguration];
  assert([[session inputs] count] == 1 && [[session outputs] count] == 1);
  assert(![session canAddInput: input]);
  assert(![session isRunning]);
  raised = NO;
  @try { [session startRunning]; }
  @catch (NSException *exception)
    { raised = [[exception name] isEqual: NSInternalInconsistencyException]; }
  assert(raised && ![session isRunning]);
  for (AVCaptureDevice *device in [AVCaptureDevice devices])
    assert([device hasMediaType: AVMediaTypeAudio]);
  error = nil;
  assert([AVCaptureDeviceInput deviceInputWithDevice: nil error: &error]
    == nil);
  assert([[error domain] isEqual: AVFoundationErrorDomain]);
  assert([error code] == AVErrorOperationNotSupportedForAsset);
  RELEASE(input);
  RELEASE(output);
  RELEASE(session);
}

static void
testBackendModels(void)
{
  AVOutputSettingsAssistant *preset = [AVOutputSettingsAssistant
    outputSettingsAssistantWithPreset: AVOutputSettingsPreset1280x720];
  assert([[[preset videoSettings] objectForKey: AVVideoWidthKey] intValue] == 1280);
  assert([AVOutputSettingsAssistant outputSettingsAssistantWithPreset: @"bad"] == nil);

  AVCaptureSlider *slider = [[AVCaptureSlider alloc] initWithLocalizedTitle: @"Gain"
    symbolName: nil minValue: 0 maxValue: 10 step: 2];
  [slider setValue: 3.2];
  assert([slider value] == 4);
  [slider setValue: 100];
  assert([slider value] == 10);
  RELEASE(slider);

  float pixels[] = { 2, 3 };
  AVDepthData *depth = [[AVDepthData alloc] initWithData:
    [NSData dataWithBytes: pixels length: sizeof(pixels)] width: 2 height: 1];
  assert([depth valueAtX: 1 y: 0] == 3 && isnan([depth valueAtX: 2 y: 0]));
  AVCaptureDepthDataOutput *a = [AVCaptureDepthDataOutput new];
  AVCapturePhotoOutput *b = [AVCapturePhotoOutput new];
  NSArray *outputs = [NSArray arrayWithObjects: a, b, nil];
  AVCaptureDataOutputSynchronizer *sync = [[AVCaptureDataOutputSynchronizer alloc]
    initWithDataOutputs: outputs];
  AVCaptureSynchronizedDepthData *first = [[AVCaptureSynchronizedDepthData alloc]
    initWithDepthData: depth timestamp: kCMTimeZero];
  AVCaptureSynchronizedSampleBufferData *second =
    [[AVCaptureSynchronizedSampleBufferData alloc] initWithSampleBuffer: nil
      timestamp: kCMTimeZero];
  assert([second sampleBufferWasDropped] && ![first depthDataWasDropped]);
  assert(![sync appendData: second forOutput: b]);
  NSArray *pair = [sync appendData: first forOutput: a];
  assert([pair firstObject] == first && [pair lastObject] == second);
  RELEASE(first);
  RELEASE(second);
  RELEASE(sync);
  RELEASE(a);
  RELEASE(b);
  RELEASE(depth);

  AVContentKeySession *keys = [AVContentKeySession contentKeySessionWithKeySystem:
    AVContentKeySystemFairPlayStreaming];
  AVContentKeyRequest *request = [keys processContentKeyRequestWithIdentifier:
    @"one" initializationData: nil options: nil];
  AVContentKeyRequest *pending = [keys processContentKeyRequestWithIdentifier:
    @"two" initializationData: nil options: nil];
  NSData *data = [NSData dataWithBytes: "test" length: 4];
  [request processContentKeyResponse: [AVContentKeyResponse
    contentKeyResponseWithFairPlayStreamingKeyResponseData: data]];
  assert([[[request response] data] isEqual: data]);
  [keys expire];
  assert([request status] == AVContentKeyRequestStatusReceivedResponse);
  assert([pending status] == AVContentKeyRequestStatusCancelled);
  assert(![keys processContentKeyRequestWithIdentifier: @"three"
    initializationData: nil options: nil]);
}

static void
testBackendClasses(NSString *path)
{
  NSString *list;
  NSEnumerator *enumerator;
  NSString *name;

  list = [NSString stringWithContentsOfFile: path
    encoding: NSUTF8StringEncoding error: NULL];
  assert(list != nil);
  enumerator = [[list componentsSeparatedByString: @"\n"] objectEnumerator];
  while ((name = [enumerator nextObject]) != nil)
    {
      Class cls;
      if ([name length] == 0) continue;
#if !GS_HAVE_NSURLSESSION
      if ([name isEqual: @"AVAggregateAssetDownloadTask"]) continue;
#endif
      cls = NSClassFromString(name);
      assert(cls != Nil);
      id object = [[cls alloc] init];
      assert(object != nil);
      RELEASE(object);
    }
}

int
main(int argc, const char **argv)
{
  CREATE_AUTORELEASE_POOL(pool);

  assert(argc == 2);
  testMetadata();
  testCompositionAndAudio();
  testMediaSelection();
  testQueueAndCapture();
  testBackendModels();
  testBackendClasses([NSString stringWithUTF8String: argv[1]]);
  RELEASE(pool);
  return 0;
}

