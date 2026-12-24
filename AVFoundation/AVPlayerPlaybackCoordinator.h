/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVPlayerPlaybackCoordinator_h_GNUSTEP_INCLUDE
#define _AVPlayerPlaybackCoordinator_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>
#import <AVFoundation/AVPlaybackCoordinator.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)
@class AVPlaybackCoordinationMedium;
@class AVPlayer;

@interface AVPlayerPlaybackCoordinator : AVPlaybackCoordinator
{
  AVPlayer *_player;
}
@property (nonatomic, readonly) AVPlayer *player;

- (id) initWithPlayer: (AVPlayer *)player;

- (void) setCoordinationMedium: (AVPlaybackCoordinationMedium *)medium;
@end
#endif
#endif
