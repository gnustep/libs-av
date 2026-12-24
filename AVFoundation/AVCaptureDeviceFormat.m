/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVCaptureDeviceFormat.h>
#import <AVFoundation/GSAVSampleBuffer.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVCaptureDeviceFormat
@synthesize mediaType = _mediaType;
@synthesize formatDescription = _formatDescription;
@synthesize dimensions = _dimensions;
@synthesize sampleRate = _sampleRate;
@synthesize channelCount = _channelCount;

- (id) initWithSampleBuffer: (GSAVSampleBuffer *)sample
{
  if ((self = [super init]))
    {
      if (!sample)
        {
          RELEASE(self);
          return nil;
        }
      ASSIGNCOPY(_mediaType, [sample mediaType]);
      ASSIGNCOPY(_formatDescription, [sample formatName]);
      _dimensions = NSMakeSize([sample width], [sample height]);
      _sampleRate = [sample sampleRate];
      _channelCount = [sample channelCount];
    }
  return self;
}

- (void) dealloc
{
  RELEASE(_mediaType);
  RELEASE(_formatDescription);
  DEALLOC
}

@end
#endif
