/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVSampleBufferVideoRenderer.h>
#import <AVFoundation/GSAVSampleBuffer.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVSampleBufferVideoRenderer
@synthesize currentSampleBuffer = _currentSampleBuffer;

- (id) init
{
  if ((self = [super init]))
    {
      _queue = [NSMutableArray new];
    }
  return self;
}

- (BOOL) enqueueSampleBuffer: (GSAVSampleBuffer *)sample
{
  if ([sample isCompressed] || ![sample width] || ![self isReadyForMoreMediaData])
    return NO;
  if (!_synchronized)
    {
      ASSIGN(_currentSampleBuffer, sample);
      return YES;
    }
  [_queue addObject: sample];
  return YES;
}

- (BOOL) isReadyForMoreMediaData
{
  return [_queue count] < 120;
}

- (void) displayAtTime: (CMTime)time
{
  _synchronized = YES;
  while ([_queue count]
         && CMTimeGetSeconds([[_queue firstObject] presentationTimeStamp])
              <= CMTimeGetSeconds(time))
    {
      ASSIGN(_currentSampleBuffer, [_queue firstObject]);
      [_queue removeObjectAtIndex: 0];
    }
}

- (void) flush
{
  [_queue removeAllObjects];
  DESTROY(_currentSampleBuffer);
}

- (void) dealloc
{
  RELEASE(_queue);
  RELEASE(_currentSampleBuffer);
  DEALLOC
}

@end
#endif
