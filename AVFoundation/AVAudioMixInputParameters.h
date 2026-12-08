/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVAudioMixInputParameters_h_GNUSTEP_INCLUDE
#define _AVAudioMixInputParameters_h_GNUSTEP_INCLUDE

#import <Foundation/NSObject.h>
#import <AVFoundation/AVTime.h>
#import <Foundation/NSArray.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVAudioMixInputParameters : NSObject <NSCopying, NSMutableCopying>
{
  CMPersistentTrackID _trackID;
  NSString * _audioTimePitchAlgorithm;
  NSMutableArray * _ramps;
}

/**
 * Returns the identifier of the media track.
 */
- (CMPersistentTrackID) trackID;

/**
 * Returns the time and pitch processing algorithm identifier.
 */
- (NSString *) audioTimePitchAlgorithm;

/**
 * Returns YES if a stored ramp contains <var>time</var>, filling each non-
 * NULL output pointer with its start volume, end volume, and time range.
 * The most recently added matching ramp wins. Returns NO without changing
 * outputs if no ramp matches.
 */
- (BOOL) getVolumeRampForTime: (CMTime)time
                 startVolume: (float *)startVolume
                   endVolume: (float *)endVolume
                   timeRange: (CMTimeRange *)timeRange;

@end

#endif

#endif
