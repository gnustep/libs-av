/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVMetadataObject.h>
#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVMetadataObject

- (id) init
{
  self = [super init];
  if (self != nil)
    {
      _time = kCMTimeInvalid;
      _duration = kCMTimeInvalid;
      _bounds = NSZeroRect;
    }
  return self;
}

- (CMTime) time
{
  return _time;
}

- (CMTime) duration
{
  return _duration;
}

- (NSRect) bounds
{
  return _bounds;
}

- (NSString *) type
{
  return _type;
}

- (void) dealloc
{
  RELEASE(_type);
  DEALLOC
}

@end

#endif
