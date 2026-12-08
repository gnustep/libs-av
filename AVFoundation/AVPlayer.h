/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVPlayer_h_GNUSTEP_INCLUDE
#define _AVPlayer_h_GNUSTEP_INCLUDE

#import <Foundation/NSObject.h>
#import <Foundation/NSURL.h>
#import <AVFoundation/AVPlayerItem.h>
#import <AVFoundation/AVTime.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

typedef enum
{
  AVPlayerStatusUnknown,
  AVPlayerStatusReadyToPlay,
  AVPlayerStatusFailed
} AVPlayerStatus;

typedef enum
{
  AVPlayerActionAtItemEndAdvance,
  AVPlayerActionAtItemEndPause,
  AVPlayerActionAtItemEndNone
} AVPlayerActionAtItemEnd;

@interface AVPlayer : NSObject
{
  AVPlayerItem *_currentItem;
  float _rate;
  AVPlayerStatus _status;
  AVPlayerActionAtItemEnd _actionAtItemEnd;
  CMTime _currentTime;
}

/**
 * Returns an autoreleased player with a player item created from
 * <var>URL</var>.
 */
+ (id) playerWithURL: (NSURL *)URL;

/**
 * Returns an autoreleased player initialized with <var>item</var>.
 */
+ (id) playerWithPlayerItem: (AVPlayerItem *)item;

/**
 * Initializes the player with <var>item</var> as its current item.
 */
- (id) initWithPlayerItem: (AVPlayerItem *)item;

/**
 * Replaces the current item with <var>item</var>; nil clears the current
 * item. Updates the player status from the item status.
 */
- (void) replaceCurrentItemWithPlayerItem: (AVPlayerItem *)item;

/**
 * Returns the current player item, or nil when none is selected.
 */
- (AVPlayerItem *) currentItem;

/**
 * Returns the receiver's current processing or playback status.
 */
- (AVPlayerStatus) status;

/**
 * Returns the playback rate multiplier; 1.0 represents normal speed.
 */
- (float) rate;

/**
 * Stores <var>rate</var> as the playback rate. This implementation does not
 * render media.
 */
- (void) setRate: (float)rate;

/**
 * Sets the playback rate to 1.0. This player currently stores playback
 * state without rendering media.
 */
- (void) play;

/**
 * Sets the playback rate to zero, preserving the stored current time.
 */
- (void) pause;

/**
 * Returns the current playback position as a CMTime value.
 */
- (CMTime) currentTime;

/**
 * Stores <var>time</var> as the current playback time. This implementation
 * does not seek a media decoder.
 */
- (void) seekToTime: (CMTime)time;

/**
 * Returns the action to take when the current item reaches its end.
 */
- (AVPlayerActionAtItemEnd) actionAtItemEnd;

/**
 * Sets the action to take at the end of the current item to
 * <var>action</var>.
 */
- (void) setActionAtItemEnd: (AVPlayerActionAtItemEnd)action;

@end

#endif

#endif
