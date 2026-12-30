/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVPlayerItem_h_GNUSTEP_INCLUDE
#define _AVPlayerItem_h_GNUSTEP_INCLUDE

#import <Foundation/NSObject.h>
#import <Foundation/NSError.h>
#import <Foundation/NSURL.h>
#import <AVFoundation/AVAsset.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

typedef enum
{
  AVPlayerItemStatusUnknown,
  AVPlayerItemStatusReadyToPlay,
  AVPlayerItemStatusFailed
} AVPlayerItemStatus;

@class AVPlayerItemOutput;
@interface AVPlayerItem : NSObject
{
  AVAsset *_asset;
  AVPlayerItemStatus _status;
  NSError *_error;
  NSMutableArray *_outputs;
}

/**
 * Returns an autoreleased player item for <var>asset</var>.
 */
+ (id) playerItemWithAsset: (AVAsset *)asset;

/**
 * Returns an autoreleased player item backed by a URL asset for
 * <var>URL</var>.
 */
+ (id) playerItemWithURL: (NSURL *)URL;

/**
 * Initializes the receiver with <var>asset</var>.
 */
- (id) initWithAsset: (AVAsset *)asset;

/**
 * Returns the asset associated with the receiver.
 */
- (AVAsset *) asset;
- (CMTime) duration;
/** GNUstep extension. Text for display from all attached legible outputs
 * that do not suppress player rendering. */
- (NSArray *) subtitleStringsAtTime: (CMTime)time;

- (NSArray *) outputs;
- (void) addOutput: (AVPlayerItemOutput *)output;
- (void) removeOutput: (AVPlayerItemOutput *)output;

/**
 * Returns the receiver's current processing or playback status.
 */
- (AVPlayerItemStatus) status;

/**
 * Returns the most recent operation error, or nil if no error is recorded.
 */
- (NSError *) error;

@end

#endif

#endif
