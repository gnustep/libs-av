/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVSampleBufferGenerator.h>
#import <AVFoundation/AVAsset.h>
#import <AVFoundation/AVSampleBufferGeneratorBatch.h>
#import <AVFoundation/AVSampleBufferRequest.h>
#import <AVFoundation/AVURLAsset.h>
#import <AVFoundation/GSAVSampleBuffer.h>
#import <AVFoundation/AVAssetTrack.h>
#import "GSAVMediaBackendPrivate.h"

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVSampleBufferGenerator
@synthesize asset = _asset;

- (id) initWithAsset: (AVAsset *)asset timebase: (id)timebase
{
  if ((self = [super init]))
    ASSIGN(_asset, asset);
  return self;
}

- (GSAVSampleBuffer *) createSampleBufferForRequest:
                        (AVSampleBufferRequest *)request
                                             error: (NSError **)error
{
  if (error)
    *error = nil;
  if (![_asset respondsToSelector: @selector(URL)] || !request
      || ![[_asset tracks] containsObject: [request track]]
      || !AVTimeIsNumeric([request startTime]) || [request startTime].value < 0)
    {
      if (error)
        *error = GSAVMediaError(@"Invalid sample request", 0);
      return nil;
    }
  GSAVDecoder *decoder = [[GSAVDecoder alloc]
    initWithURL: [(AVURLAsset *)_asset URL]
    streamIndex: [[request track] trackID] - 1
       settings: [request outputSettings]
      timeRange: CMTimeRangeMake([request startTime], kCMTimeIndefinite)
          error: error];
  GSAVSampleBuffer *sample = [decoder copyNextSampleWithError: error];
  RELEASE(decoder);
  return sample;
}

- (AVSampleBufferGeneratorBatch *) makeBatch
{
  return AUTORELEASE(
    [[AVSampleBufferGeneratorBatch alloc] initWithGenerator: self]);
}

- (void) dealloc
{
  RELEASE(_asset);
  DEALLOC
}

@end
#endif
