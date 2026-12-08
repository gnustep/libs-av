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

/**
 * Returns an autoreleased queue player initialized with <var>items</var> in
 * playback order.
 */
+ (id) queuePlayerWithItems: (NSArray *)items;

/**
 * Initializes a queue player with <var>items</var> in playback order.
 * Invalid or duplicate items raise NSInvalidArgumentException.
 */
- (id) initWithItems: (NSArray *)items;

/**
 * Returns the items in their stored order.
 */
- (NSArray *) items;

/**
 * Returns YES if <var>item</var> is a player item not already in the queue
 * and <var>afterItem</var> is nil or belongs to the queue.
 */
- (BOOL) canInsertItem: (AVPlayerItem *)item
               afterItem: (AVPlayerItem *)afterItem;

/**
 * Inserts <var>item</var> after <var>afterItem</var>, or at the end when
 * <var>afterItem</var> is nil. Raises NSInvalidArgumentException for
 * invalid or duplicate items.
 */
- (void) insertItem: (AVPlayerItem *)item afterItem: (AVPlayerItem *)afterItem;

/**
 * Removes <var>item</var> from the queue. Removing the current item
 * advances playback to the next item.
 */
- (void) removeItem: (AVPlayerItem *)item;

/**
 * Removes all queued items and clears the current player item.
 */
- (void) removeAllItems;

/**
 * Discards the first queued item and selects the next item, resetting its
 * time to zero and preserving the playback rate.
 */
- (void) advanceToNextItem;

@end

#endif

#endif
