/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVPlaybackCoordinator_h_GNUSTEP_INCLUDE
#define _AVPlaybackCoordinator_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>
#import <AVFoundation/AVTime.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)
@class AVPlaybackCoordinationMedium;

@interface AVPlaybackCoordinator : NSObject
{
  AVPlaybackCoordinationMedium *_coordinationMedium;
}
@property (nonatomic, retain) AVPlaybackCoordinationMedium *coordinationMedium;

- (id) init;

- (void) coordinateRate: (float)rate time: (CMTime)time;
@end
#endif
#endif
