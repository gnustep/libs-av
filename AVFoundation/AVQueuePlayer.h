/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVQueuePlayer_h_GNUSTEP_INCLUDE
#define _AVQueuePlayer_h_GNUSTEP_INCLUDE

#import <AVFoundation/AVPlayer.h>
#import <Foundation/NSArray.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVQueuePlayer : AVPlayer
{
  NSMutableArray * _queueItems;
}

+ (id) queuePlayerWithItems: (NSArray *)items;
- (id) initWithItems: (NSArray *)items;
- (NSArray *) items;
- (BOOL) canInsertItem: (AVPlayerItem *)item
               afterItem: (AVPlayerItem *)afterItem;
- (void) insertItem: (AVPlayerItem *)item afterItem: (AVPlayerItem *)afterItem;
- (void) removeItem: (AVPlayerItem *)item;
- (void) removeAllItems;
- (void) advanceToNextItem;
@end

#endif

#endif
