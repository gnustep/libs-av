/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVAudioMixInputParameters.h>
#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVAudioMixInputParameters

- (id) init
{
  self = [super init];
  if (self != nil)
    {
      _ramps = [[NSMutableArray alloc] init];
    }
  return self;
}

- (CMPersistentTrackID) trackID
{
  return _trackID;
}

- (NSString *) audioTimePitchAlgorithm
{
  return _audioTimePitchAlgorithm;
}

- (void) dealloc
{
  RELEASE(_audioTimePitchAlgorithm);
  RELEASE(_ramps);
  DEALLOC
}

- (BOOL) getVolumeRampForTime: (CMTime)time
                 startVolume: (float *)startVolume
                   endVolume: (float *)endVolume
                   timeRange: (CMTimeRange *)timeRange
{
  NSEnumerator *enumerator;
  NSDictionary *ramp;

  if (!AVTimeIsNumeric(time)) return NO;
  enumerator = [_ramps reverseObjectEnumerator];
  while ((ramp = [enumerator nextObject]) != nil)
    {
      CMTimeRange range;
      double offset;

      [[ramp objectForKey: @"range"] getValue: &range];
      if (time.epoch != range.start.epoch) continue;
      offset = CMTimeGetSeconds(time) - CMTimeGetSeconds(range.start);
      if (offset >= 0 && ((range.duration.flags & kCMTimeFlags_Indefinite)
        || offset < CMTimeGetSeconds(range.duration)))
        {
          if (startVolume != NULL)
            *startVolume = [[ramp objectForKey: @"start"] floatValue];
          if (endVolume != NULL)
            *endVolume = [[ramp objectForKey: @"end"] floatValue];
          if (timeRange != NULL) *timeRange = range;
          return YES;
        }
    }
  return NO;
}

- (id) copyWithZone: (NSZone *)zone
{
  AVAudioMixInputParameters *copy;

  copy = [[NSClassFromString(@"AVAudioMixInputParameters")
    allocWithZone: zone] init];
  copy->_trackID = _trackID;
  ASSIGNCOPY(copy->_audioTimePitchAlgorithm, _audioTimePitchAlgorithm);
  ASSIGNMUTABLECOPY(copy->_ramps, _ramps);
  return copy;
}

- (id) mutableCopyWithZone: (NSZone *)zone
{
  AVAudioMixInputParameters *copy;

  copy = [[NSClassFromString(@"AVMutableAudioMixInputParameters")
    allocWithZone: zone] init];
  copy->_trackID = _trackID;
  ASSIGNCOPY(copy->_audioTimePitchAlgorithm, _audioTimePitchAlgorithm);
  ASSIGNMUTABLECOPY(copy->_ramps, _ramps);
  return copy;
}

@end

#endif
