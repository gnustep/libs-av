/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVSampleBufferDisplayLayer.h>
#import <AVFoundation/AVSampleBufferVideoRenderer.h>
#import <AVFoundation/GSAVSampleBuffer.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVSampleBufferDisplayLayer
@synthesize sampleBufferRenderer = _sampleBufferRenderer;

- (id) init
{
  if ((self = [super init]))
    {
      _sampleBufferRenderer = [AVSampleBufferVideoRenderer new];
    }
  return self;
}

- (BOOL) enqueueSampleBuffer: (GSAVSampleBuffer *)sample
{
  return [_sampleBufferRenderer enqueueSampleBuffer: sample];
}

- (BOOL) isReadyForMoreMediaData
{
  return [_sampleBufferRenderer isReadyForMoreMediaData];
}

- (GSAVSampleBuffer *) displayedSampleBuffer
{
  return [_sampleBufferRenderer currentSampleBuffer];
}

- (void) displayAtTime: (CMTime)time
{
  [_sampleBufferRenderer displayAtTime: time];
}

- (void) flush
{
  [_sampleBufferRenderer flush];
}

- (void) flushAndRemoveImage
{
  [self flush];
}

- (void) dealloc
{
  RELEASE(_sampleBufferRenderer);
  DEALLOC
}

@end
#endif
