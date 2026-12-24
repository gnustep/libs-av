/* Copyright (C) 2026 Free Software Foundation, Inc.

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <Foundation/Foundation.h>
#import <AVFoundation/AVFoundation.h>
#include <assert.h>
#include <math.h>

static AVAssetReaderTrackOutput *
addOutput(AVAssetReader *reader, NSString *type, BOOL decoded)
{
  NSArray *tracks = [[reader asset] tracksWithMediaType: type];
  AVAssetReaderTrackOutput *output;

  assert([tracks count] != 0);
  output = [AVAssetReaderTrackOutput assetReaderTrackOutputWithTrack:
    [tracks objectAtIndex: 0] outputSettings: decoded ? [NSDictionary dictionary]
      : nil];
  [reader addOutput: output];
  return output;
}

static NSDictionary *
videoSettings(void)
{
  return [NSDictionary dictionaryWithObjectsAndKeys:
    GSAVVideoCodecMPEG4, AVVideoCodecKey,
    [NSNumber numberWithInt: 64], AVVideoWidthKey,
    [NSNumber numberWithInt: 48], AVVideoHeightKey,
    [NSDictionary dictionaryWithObject: [NSNumber numberWithInt: 10]
      forKey: AVVideoExpectedSourceFrameRateKey], AVVideoCompressionPropertiesKey,
    nil];
}

static NSDictionary *
metadataSettings(void)
{
  return [NSDictionary dictionaryWithObject: @"id3" forKey: GSAVMetadataFormatKey];
}

static AVTimedMetadataGroup *
metadataGroup(CMTime start, CMTime duration)
{
  AVMetadataItem *item;
  AVMetadataItem *binary;
  AVTimedMetadataGroup *group;
  const unsigned char bytes[] = { 0, 0xff, 0x34, 0 };

  item = [[AVMetadataItem alloc] initWithKey: AVMetadataCommonKeyTitle
    keySpace: AVMetadataKeySpaceCommon value: @"Caf\u00e9"];
  binary = [[AVMetadataItem alloc] initWithKey: @"PRIV:example.test"
    keySpace: AVMetadataKeySpaceID3
    value: [NSData dataWithBytes: bytes length: sizeof(bytes)]];
  group = AUTORELEASE(([[AVTimedMetadataGroup alloc] initWithItems:
    [NSArray arrayWithObjects: item, binary, nil]
    timeRange: CMTimeRangeMake(start, duration)]));
  RELEASE(item);
  RELEASE(binary);
  return group;
}

static void
transcode(NSString *directory, BOOL decoded)
{
  AVURLAsset *asset;
  AVAssetReader *reader;
  AVAssetReaderTrackOutput *video;
  AVAssetReaderTrackOutput *audio;
  AVAssetWriter *writer;
  AVAssetWriterInput *videoInput;
  AVAssetWriterInput *audioInput;
  GSAVSampleBuffer *sample;
  NSError *error = nil;
  BOOL videoDone = NO;
  BOOL audioDone = NO;
  NSUInteger frames = 0;
  NSUInteger audioSamples = 0;
  CMTime last = kCMTimeInvalid;
  NSDictionary *audioSettings;
  NSString *outputName = decoded ? @"encoded.mp4" : @"remuxed.mkv";

  asset = [[AVURLAsset alloc] initWithURL: [NSURL fileURLWithPath:
    [directory stringByAppendingPathComponent: @"input.mkv"]] options: nil];
  assert(AVTimeIsNumeric([asset duration]));
  reader = [[AVAssetReader alloc] initWithAsset: asset error: &error];
  assert(reader != nil && error == nil);
  video = addOutput(reader, AVMediaTypeVideo, decoded);
  audio = addOutput(reader, AVMediaTypeAudio, decoded);
  writer = [[AVAssetWriter alloc] initWithURL: [NSURL fileURLWithPath:
    [directory stringByAppendingPathComponent: outputName]]
    fileType: decoded ? AVFileTypeMPEG4 : GSAVFileTypeMatroska error: &error];
  audioSettings = [NSDictionary dictionaryWithObjectsAndKeys:
    @"aac", GSAVAudioCodecKey, [NSNumber numberWithInt: 48000], AVSampleRateKey,
    [NSNumber numberWithInt: 1], AVNumberOfChannelsKey, nil];
  videoInput = [AVAssetWriterInput assetWriterInputWithMediaType: AVMediaTypeVideo
    outputSettings: decoded ? videoSettings() : nil];
  audioInput = [AVAssetWriterInput assetWriterInputWithMediaType: AVMediaTypeAudio
    outputSettings: decoded ? audioSettings : nil];
  [writer addInput: videoInput];
  [writer addInput: audioInput];
  assert([writer startWriting]);
  [writer startSessionAtSourceTime: kCMTimeZero];
  assert([reader startReading]);
  while (!videoDone || !audioDone)
    {
      CREATE_AUTORELEASE_POOL(iteration);
      if (!videoDone)
        {
          sample = [video copyNextSampleBuffer];
          if (sample == nil) videoDone = YES;
          else
            {
              if (decoded)
                {
                  assert([sample width] == 64 && [sample height] == 48);
                  assert([[sample formatName] isEqual: @"rgb24"]);
                  if (frames == 0)
                    assert([[sample data] isEqual: [NSData dataWithContentsOfFile:
                      [directory stringByAppendingPathComponent: @"first.rgb"]]]);
                  if (AVTimeIsNumeric(last))
                    assert(CMTimeGetSeconds([sample presentationTimeStamp])
                      > CMTimeGetSeconds(last));
                  last = [sample presentationTimeStamp];
                }
              if (![videoInput appendSampleBuffer: sample])
                { NSLog(@"Video writer error: %@", [writer error]); abort(); }
              ++frames;
              RELEASE(sample);
            }
        }
      if (!audioDone)
        {
          sample = [audio copyNextSampleBuffer];
          if (sample == nil) audioDone = YES;
          else
            {
              if (decoded)
                {
                  assert([sample channelCount] == 1 && [sample sampleRate] == 48000);
                  assert([[sample formatName] isEqual: @"flt"]);
                  audioSamples += [sample numberOfSamples];
                }
              if (![audioInput appendSampleBuffer: sample])
                { NSLog(@"Audio writer error: %@", [writer error]); abort(); }
              RELEASE(sample);
            }
        }
      RELEASE(iteration);
    }
  if ([reader error] != nil) NSLog(@"Reader error: %@", [reader error]);
  assert([reader status] == AVAssetReaderStatusCompleted);
  assert(frames == 10);
  if (decoded) assert(audioSamples == 48000);
  [videoInput markAsFinished];
  [audioInput markAsFinished];
  if (![writer finishWriting])
    { NSLog(@"Finish error: %@", [writer error]); abort(); }
  assert([writer status] == AVAssetWriterStatusCompleted);
  assert(![videoInput isReadyForMoreMediaData]);
  RELEASE(writer);
  RELEASE(reader);
  RELEASE(asset);
}

static void
writeMetadata(NSString *directory)
{
  AVAssetWriter *writer;
  AVAssetWriterInput *input;
  AVAssetWriterInputMetadataAdaptor *adaptor;
  NSError *error = nil;
  AVTimedMetadataGroup *group;
  int test;
  NSFileManager *manager = [NSFileManager defaultManager];

  for (test = 0; test < 5; test++)
    {
      NSString *path = [directory stringByAppendingPathComponent:
        [NSString stringWithFormat: @"metadata-%d.ts", test]];
      writer = [[AVAssetWriter alloc] initWithURL: [NSURL fileURLWithPath: path]
        fileType: test == 4 ? AVFileTypeMPEG4 : GSAVFileTypeMPEGTS error: &error];
      input = [AVAssetWriterInput assetWriterInputWithMediaType: AVMediaTypeMetadata
        outputSettings: metadataSettings()];
      adaptor = [AVAssetWriterInputMetadataAdaptor
        assetWriterInputMetadataAdaptorWithAssetWriterInput: input];
      assert(adaptor != nil && [adaptor assetWriterInput] == input);
      [writer addInput: input];
      assert(![adaptor appendTimedMetadataGroup:
        metadataGroup(CMTimeMake(1, 1), kCMTimeZero)]);
      if (test == 4)
        {
          assert(![writer startWriting]);
          assert([writer error] != nil);
          assert(![manager fileExistsAtPath: path]);
          RELEASE(writer);
          continue;
        }
      assert([writer startWriting]);
      [writer startSessionAtSourceTime: kCMTimeZero];
      assert([adaptor appendTimedMetadataGroup:
        metadataGroup(CMTimeMake(1, 1), kCMTimeZero)]);
      if (test == 1)
        {
          assert(![adaptor appendTimedMetadataGroup:
            metadataGroup(CMTimeMake(1, 2), kCMTimeZero)]);
        }
      else if (test == 2)
        {
          assert(![adaptor appendTimedMetadataGroup:
            metadataGroup(CMTimeMake(2, 1), CMTimeMake(1, 1))]);
        }
      else if (test == 3)
        {
          AVMetadataItem *item = [[AVMetadataItem alloc] initWithKey: @"APIC"
            keySpace: AVMetadataKeySpaceID3 value: [NSData data]];
          group = AUTORELEASE([[AVTimedMetadataGroup alloc] initWithItems:
            [NSArray arrayWithObject: item]
            timeRange: CMTimeRangeMake(CMTimeMake(2, 1), kCMTimeZero)]);
          RELEASE(item);
          assert(![adaptor appendTimedMetadataGroup: group]);
        }
      else
        {
          assert([adaptor appendTimedMetadataGroup:
            metadataGroup(CMTimeMake(2, 1), kCMTimeZero)]);
          [input markAsFinished];
          assert(![adaptor appendTimedMetadataGroup:
            metadataGroup(CMTimeMake(3, 1), kCMTimeZero)]);
          assert([writer finishWriting]);
          AVAsset *asset = [AVAsset assetWithURL: [NSURL fileURLWithPath: path]];
          AVPlayerItemMetadataOutput *output = [AVPlayerItemMetadataOutput new];
          assert([output loadMetadataFromAsset: asset]);
          assert([[output timedMetadataGroups] count] == 2);
          NSArray *items = [[[output timedMetadataGroups] firstObject] items];
          assert([[(AVMetadataItem *)[items firstObject] value] isEqual: @"Caf\u00e9"]);
          assert([[[items lastObject] key] isEqual: @"PRIV:example.test"]);
          assert([[(AVMetadataItem *)[items lastObject] value] length] == 4);
          RELEASE(output);
        }
      if (test != 0)
        {
          assert([writer status] == AVAssetWriterStatusFailed);
          assert([writer error] != nil);
          assert(![writer finishWriting]);
          assert(![manager fileExistsAtPath: path]);
        }
      RELEASE(writer);
    }
}

int
main(int argc, const char **argv)
{
  CREATE_AUTORELEASE_POOL(pool);
  NSString *directory;

  assert(argc == 2 && GSAVMediaBackendAvailable());
  directory = [NSString stringWithUTF8String: argv[1]];
  transcode(directory, YES);
  transcode(directory, NO);
  writeMetadata(directory);
  RELEASE(pool);
  return 0;
}

