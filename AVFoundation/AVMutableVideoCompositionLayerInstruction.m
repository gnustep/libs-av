/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVMutableVideoCompositionLayerInstruction.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVMutableVideoCompositionLayerInstruction

+ (id) videoCompositionLayerInstruction
{
  return AUTORELEASE([self new]);
}

- (void) setTrackID: (CMPersistentTrackID)trackID
{
  _trackID = trackID;
}

- (void) setOpacity: (float)value atTime: (CMTime)time
{
  [self setOpacityRampFromStartOpacity: value
                          toEndOpacity: value
                             timeRange: CMTimeRangeMake(time, kCMTimeIndefinite)];
}

- (void) setOpacityRampFromStartOpacity: (float)start
                          toEndOpacity: (float)end
                             timeRange: (CMTimeRange)range
{
  if (!AVTimeIsNumeric(range.start)
      || !(start >= 0 && start <= 1 && end >= 0 && end <= 1)
      || (!(range.duration.flags & kCMTimeFlags_Indefinite)
          && CMTimeGetSeconds(range.duration) <= 0))
    [NSException raise: NSInvalidArgumentException format: @"Invalid opacity ramp"];
  [_ramps
    addObject: [NSDictionary
                dictionaryWithObjectsAndKeys: [NSNumber numberWithFloat: start],
                                             @"start",
                                             [NSNumber numberWithFloat: end],
                                             @"end",
                                             [NSValue value:&range
                                               withObjCType: @encode(CMTimeRange)],
                                             @"range", nil]];
}

@end
#endif
