/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVPlayerItemOutput.h>
#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVPlayerItemOutput

- (id) init
{
  self = [super init];
  if (self != nil)
    {
      _suppressesPlayerRendering = NO;
    }
  return self;
}

- (BOOL) suppressesPlayerRendering
{
  return _suppressesPlayerRendering;
}

- (void) setSuppressesPlayerRendering: (BOOL)value
{
  _suppressesPlayerRendering = value;
}

- (CMTime) itemTimeForHostTime: (NSTimeInterval)hostTime
{
  return kCMTimeInvalid;
}

- (CMTime) itemTimeForMachAbsoluteTime: (int64_t)absoluteTime
{
  return kCMTimeInvalid;
}

@end

#endif
