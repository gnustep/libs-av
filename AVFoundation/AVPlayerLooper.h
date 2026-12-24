/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVPlayerLooper_h_GNUSTEP_INCLUDE
#define _AVPlayerLooper_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)
@class AVPlayerItem;
@class AVQueuePlayer;

@interface AVPlayerLooper : NSObject
{
  NSMutableArray *_replicas;
  AVQueuePlayer *_player;
  AVPlayerItem *_templateItem;
  NSInteger _loopCount;
}
@property (nonatomic, readonly) AVQueuePlayer *player;
@property (nonatomic, readonly) AVPlayerItem *templateItem;
@property (nonatomic, readonly) NSInteger loopCount;

+ (id) playerLooperWithPlayer: (AVQueuePlayer *)player
                templateItem: (AVPlayerItem *)item;

- (id) initWithPlayer: (AVQueuePlayer *)player templateItem: (AVPlayerItem *)item;

- (NSArray *) loopingPlayerItems;

- (void) disableLooping;
@end
#endif
#endif
