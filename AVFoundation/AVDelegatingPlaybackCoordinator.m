/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVDelegatingPlaybackCoordinator.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVDelegatingPlaybackCoordinator
@synthesize delegate = _delegate;

- (id) initWithDelegate: (id)delegate
{
  if ((self = [super init]))
    _delegate = delegate;
  return self;
}

- (void) coordinateRate: (float)rate time: (CMTime)time
{
  [super coordinateRate: rate time: time];
  if ([_delegate respondsToSelector: @selector(playbackCoordinator:
                                                didCoordinateRate: time:)])
    [_delegate playbackCoordinator: self didCoordinateRate: rate time: time];
}

@end
#endif
