/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVCaptureTimecodeGenerator.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVCaptureTimecodeGenerator
@synthesize framesPerSecond = _framesPerSecond;

- (id) init
{
  if ((self = [super init]))
    {
      _framesPerSecond = 30;
    }
  return self;
}

- (id) initWithFramesPerSecond: (NSInteger)fps
{
  if ((self = [super init]))
    {
      if (fps < 1 || fps > 120)
        {
          RELEASE(self);
          return nil;
        }
      _framesPerSecond = fps;
    }
  return self;
}

- (NSString *) timecodeForTime: (CMTime)time
{
  if (!AVTimeIsNumeric(time) || time.value < 0)
    return nil;
  long long f = (long long)time.value * _framesPerSecond / time.timescale;
  long long s = f / _framesPerSecond;
  return [NSString stringWithFormat: @"%02lld:%02lld:%02lld:%02lld", s / 3600,
                                    s / 60 % 60, s % 60, f % _framesPerSecond];
}

@end
#endif
