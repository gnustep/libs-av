/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVMutableAudioMixInputParameters.h>
#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVMutableAudioMixInputParameters

+ (id) audioMixInputParameters
{
  return [self audioMixInputParametersWithTrack: nil];
}

+ (id) audioMixInputParametersWithTrack: (AVAssetTrack *)track
{
  AVMutableAudioMixInputParameters *parameters;

  parameters = AUTORELEASE([[self alloc] init]);
  [parameters setTrackID: [track trackID]];
  return parameters;
}

- (void) setTrackID: (CMPersistentTrackID)value
{
  _trackID = value;
}

- (void) setAudioTimePitchAlgorithm: (NSString *)value
{
  ASSIGNCOPY(_audioTimePitchAlgorithm, value);
}

- (void) setVolume: (float)volume atTime: (CMTime)time
{
  [self setVolumeRampFromStartVolume: volume toEndVolume: volume
    timeRange: CMTimeRangeMake(time, kCMTimeIndefinite)];
}

- (void) setVolumeRampFromStartVolume: (float)startVolume
                        toEndVolume: (float)endVolume
                          timeRange: (CMTimeRange)timeRange
{
  NSDictionary *ramp;

  if (!AVTimeIsNumeric(timeRange.start)
    || (!(timeRange.duration.flags & kCMTimeFlags_Indefinite)
      && (!AVTimeIsNumeric(timeRange.duration)
        || timeRange.duration.value <= 0))
    || !(startVolume >= 0.0f && startVolume <= 1.0f)
    || !(endVolume >= 0.0f && endVolume <= 1.0f))
    {
      [NSException raise: NSInvalidArgumentException
                  format: @"Invalid volume ramp"];
    }
  ramp = [NSDictionary dictionaryWithObjectsAndKeys:
    [NSValue value: &timeRange withObjCType: @encode(CMTimeRange)], @"range",
    [NSNumber numberWithFloat: startVolume], @"start",
    [NSNumber numberWithFloat: endVolume], @"end", nil];
  [_ramps addObject: ramp];
}

@end

#endif
