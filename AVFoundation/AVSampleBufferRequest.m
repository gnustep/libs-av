/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVSampleBufferRequest.h>
#import <AVFoundation/AVAssetTrack.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVSampleBufferRequest
@synthesize track = _track;
@synthesize startTime = _startTime;
@synthesize outputSettings = _outputSettings;

- (id) initWithTrack: (AVAssetTrack *)track
{
  if ((self = [super init]))
    {
      ASSIGN(_track, track);
      _startTime = kCMTimeZero;
      _outputSettings = [NSDictionary new];
    }
  return self;
}

- (void) dealloc
{
  RELEASE(_track);
  RELEASE(_outputSettings);
  DEALLOC
}

@end
#endif
