/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVPlayerItemTrack_h_GNUSTEP_INCLUDE
#define _AVPlayerItemTrack_h_GNUSTEP_INCLUDE

#import <Foundation/NSObject.h>
#import <AVFoundation/AVAssetTrack.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVPlayerItemTrack : NSObject
{
  AVAssetTrack * _assetTrack;
  BOOL _enabled;
  NSString * _videoFieldMode;
}

/**
 * Initializes an enabled player item track retaining <var>track</var>.
 */
- (id) initWithAssetTrack: (AVAssetTrack *)track;

/**
 * Returns the asset track represented by this player item track.
 */
- (AVAssetTrack *) assetTrack;

/**
 * Returns YES if the receiver is enabled.
 */
- (BOOL) isEnabled;

/**
 * Sets the enabled state to <var>enabled</var>.
 */
- (void) setEnabled: (BOOL)enabled;

/**
 * Returns the video field handling mode.
 */
- (NSString *) videoFieldMode;

/**
 * Sets the video field handling mode to <var>mode</var>.
 */
- (void) setVideoFieldMode: (NSString *)mode;

/**
 * Returns the current video frame rate. This implementation returns zero.
 */
- (float) currentVideoFrameRate;

@end

#endif

#endif
