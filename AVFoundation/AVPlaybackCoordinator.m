/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVPlaybackCoordinator.h>
#import <AVFoundation/AVPlaybackCoordinationMedium.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVPlaybackCoordinator
@synthesize coordinationMedium = _coordinationMedium;

- (id) init
{
  if ((self = [super init]))
    {
      _coordinationMedium = [AVPlaybackCoordinationMedium new];
    }
  return self;
}

- (void) coordinateRate: (float)rate time: (CMTime)time
{
  [_coordinationMedium coordinateRate: rate time: time];
}

- (void) dealloc
{
  RELEASE(_coordinationMedium);
  DEALLOC
}

@end
#endif
