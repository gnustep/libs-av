/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVCaptureSynchronizedSampleBufferData.h>
#import <AVFoundation/GSAVSampleBuffer.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVCaptureSynchronizedSampleBufferData
@synthesize sampleBuffer = _sampleBuffer;

- (id) initWithSampleBuffer: (GSAVSampleBuffer *)data timestamp: (CMTime)timestamp
{
  if ((self = [super init]))
    {
      ASSIGN(_sampleBuffer, data);
      _timestamp = timestamp;
    }
  return self;
}

- (BOOL) sampleBufferWasDropped
{
  return _sampleBuffer == nil;
}

- (void) dealloc
{
  RELEASE(_sampleBuffer);
  DEALLOC
}

@end
#endif
