/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVAssetImageGenerator.h>
#import "GSAVAssetIOPrivate.h"
#import <AVFoundation/AVURLAsset.h>
#include <math.h>

@implementation AVAssetImageGenerator

+ (id) assetImageGeneratorWithAsset: (AVAsset *)asset
{
  return AUTORELEASE([[self alloc] initWithAsset: asset]);
}

- (id) initWithAsset: (AVAsset *)asset
{
  self = [super init];
  if (self != nil)
    {
      if (asset == nil || !GSAVMediaBackendAvailable())
        { RELEASE(self); return nil; }
      ASSIGN(_asset, asset);
    }
  return self;
}

- (void) dealloc
{
  RELEASE(_asset);
  DEALLOC
}

- (AVAsset *) asset
{
  return _asset;
}

- (NSSize) maximumSize
{
  return _maximumSize;
}

- (void) setMaximumSize: (NSSize)size
{
  if (!isfinite(size.width) || !isfinite(size.height)
    || size.width < 0 || size.height < 0)
    [NSException raise: NSInvalidArgumentException format: @"Invalid image size"];
  _maximumSize = size;
}

- (GSAVSampleBuffer *) copyImageAtTime: (CMTime)time
                          actualTime: (CMTime *)actualTime
                               error: (NSError **)error
{
  AVAssetReader *reader;
  AVAssetReaderTrackOutput *output;
  GSAVSampleBuffer *sample = nil;
  NSArray *tracks = [_asset tracksWithMediaType: AVMediaTypeVideo];
  NSError *failure = nil;

  if (error != NULL) *error = nil;
  if (actualTime != NULL) *actualTime = kCMTimeInvalid;
  if (!AVTimeIsNumeric(time) || time.value < 0 || [tracks count] == 0)
    {
      if (error != NULL) *error = GSAVMediaError(@"Invalid image request", 0);
      return nil;
    }
  reader = [[AVAssetReader alloc] initWithAsset: _asset error: &failure];
  if (reader != nil)
    {
      [reader setTimeRange: CMTimeRangeMake(time, kCMTimeIndefinite)];
      output = [AVAssetReaderTrackOutput assetReaderTrackOutputWithTrack:
        [tracks objectAtIndex: 0] outputSettings: [NSDictionary dictionary]];
      [reader addOutput: output];
      if ([reader startReading]) sample = [output copyNextSampleBuffer];
      failure = [reader error];
      if (sample != nil && (_maximumSize.width > 0 || _maximumSize.height > 0))
        {
          double scale = 1.0;
          NSMutableDictionary *settings = [NSMutableDictionary dictionary];
          CMTime selectedTime = [sample presentationTimeStamp];
          if (_maximumSize.width > 0)
            scale = MIN(scale, _maximumSize.width / [sample width]);
          if (_maximumSize.height > 0)
            scale = MIN(scale, _maximumSize.height / [sample height]);
          [settings setObject: [NSNumber numberWithInt:
            MAX(1, (int)floor([sample width] * scale))] forKey: AVVideoWidthKey];
          [settings setObject: [NSNumber numberWithInt:
            MAX(1, (int)floor([sample height] * scale))] forKey: AVVideoHeightKey];
          RELEASE(sample);
          RELEASE(reader);
          reader = [[AVAssetReader alloc] initWithAsset: _asset error: &failure];
          [reader setTimeRange: CMTimeRangeMake(selectedTime, kCMTimeIndefinite)];
          output = [AVAssetReaderTrackOutput assetReaderTrackOutputWithTrack:
            [tracks objectAtIndex: 0] outputSettings: settings];
          [reader addOutput: output];
          sample = [reader startReading] ? [output copyNextSampleBuffer] : nil;
          failure = [reader error];
        }
    }
  if (sample == nil && failure == nil)
    failure = GSAVMediaError(@"No video frame exists at the requested time", 0);
  if (error != NULL) *error = AUTORELEASE(RETAIN(failure));
  if (sample != nil && actualTime != NULL)
    *actualTime = [sample presentationTimeStamp];
  RELEASE(reader);
  return sample;
}

@end
