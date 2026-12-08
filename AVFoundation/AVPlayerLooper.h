/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVPlayerLooper_h_GNUSTEP_INCLUDE
#define _AVPlayerLooper_h_GNUSTEP_INCLUDE

#import <Foundation/NSObject.h>
#import <Foundation/Foundation.h>
#import <AVFoundation/AVQueuePlayer.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVPlayerLooper : NSObject

/** Unavailable until the required backend is integrated. */
- (id) init;

/**
 * Returns nil because automatic looping with <var>player</var> and
 * <var>item</var> requires an unavailable playback backend.
 */
+ (id) playerLooperWithPlayer: (AVQueuePlayer *)player
                templateItem: (AVPlayerItem *)item;

@end

#endif

#endif
