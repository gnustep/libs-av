/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVMutableAudioMixInputParameters_h_GNUSTEP_INCLUDE
#define _AVMutableAudioMixInputParameters_h_GNUSTEP_INCLUDE

#import <AVFoundation/AVAudioMixInputParameters.h>
#import <AVFoundation/AVAssetTrack.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVMutableAudioMixInputParameters : AVAudioMixInputParameters

/**
 * Returns autoreleased mutable audio mix parameters with an unspecified
 * track identifier.
 */
+ (id) audioMixInputParameters;

/**
 * Returns autoreleased mutable audio mix parameters using the identifier of
 * <var>track</var>.
 */
+ (id) audioMixInputParametersWithTrack: (AVAssetTrack *)track;

/**
 * Sets the target track identifier to <var>trackID</var>.
 */
- (void) setTrackID: (CMPersistentTrackID)trackID;

/**
 * Sets the time and pitch processing algorithm identifier to
 * <var>algorithm</var>.
 */
- (void) setAudioTimePitchAlgorithm: (NSString *)algorithm;

/**
 * Stores a constant <var>volume</var> starting at <var>time</var>. Volume
 * must be between 0.0 and 1.0 and time must be numeric, otherwise
 * NSInvalidArgumentException is raised.
 */
- (void) setVolume: (float)volume atTime: (CMTime)time;

/**
 * Stores a ramp from <var>startVolume</var> to <var>endVolume</var> over
 * <var>timeRange</var>. Volumes must be between 0.0 and 1.0; the range must
 * have a numeric start and a positive or indefinite duration. Invalid
 * arguments raise NSInvalidArgumentException.
 */
- (void) setVolumeRampFromStartVolume: (float)startVolume
                        toEndVolume: (float)endVolume
                          timeRange: (CMTimeRange)timeRange;

@end

#endif

#endif
