/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVPlayerPlaybackCoordinator.h>
#import <AVFoundation/AVPlaybackCoordinationMedium.h>
#import <AVFoundation/AVPlayer.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVPlayerPlaybackCoordinator
@synthesize player = _player;

- (id) initWithPlayer: (AVPlayer *)player
{
  if ((self = [super init]))
    {
      ASSIGN(_player, player);
      [_coordinationMedium addPlayer: player];
    }
  return self;
}

- (void) setCoordinationMedium: (AVPlaybackCoordinationMedium *)medium
{
  [_coordinationMedium removePlayer: _player];
  [super setCoordinationMedium: medium];
  [medium addPlayer: _player];
}

- (void) dealloc
{
  [_coordinationMedium removePlayer: _player];
  RELEASE(_player);
  DEALLOC
}

@end
#endif
