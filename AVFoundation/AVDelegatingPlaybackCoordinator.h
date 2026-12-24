/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVDelegatingPlaybackCoordinator_h_GNUSTEP_INCLUDE
#define _AVDelegatingPlaybackCoordinator_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>
#import <AVFoundation/AVPlaybackCoordinator.h>
#import <AVFoundation/AVTime.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)
@protocol GSAVPlaybackCoordinationDelegate

- (void) playbackCoordinator: (AVPlaybackCoordinator *)coordinator
          didCoordinateRate: (float)rate
                       time: (CMTime)time;
@end

@interface AVDelegatingPlaybackCoordinator : AVPlaybackCoordinator
{
  id _delegate;
}
@property (nonatomic, assign) id delegate;

- (id) initWithDelegate: (id)delegate;

- (void) coordinateRate: (float)rate time: (CMTime)time;
@end
#endif
#endif
