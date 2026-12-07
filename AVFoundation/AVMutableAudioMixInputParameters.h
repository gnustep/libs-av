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

+ (id) audioMixInputParameters;
+ (id) audioMixInputParametersWithTrack: (AVAssetTrack *)track;
- (void) setTrackID: (CMPersistentTrackID)trackID;
- (void) setAudioTimePitchAlgorithm: (NSString *)algorithm;
- (void) setVolume: (float)volume atTime: (CMTime)time;
- (void) setVolumeRampFromStartVolume: (float)startVolume
                        toEndVolume: (float)endVolume
                          timeRange: (CMTimeRange)timeRange;
@end

#endif

#endif
