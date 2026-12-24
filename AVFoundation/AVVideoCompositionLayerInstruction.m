/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVVideoCompositionLayerInstruction.h>
#import <AVFoundation/AVAssetTrack.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVVideoCompositionLayerInstruction
@synthesize trackID = _trackID;

- (id) init
{
  if ((self = [super init]))
    {
      _ramps = [NSMutableArray new];
    }
  return self;
}

+ (id) videoCompositionLayerInstructionWithAssetTrack: (AVAssetTrack *)track
{
  if (!track)
    return nil;
  AVVideoCompositionLayerInstruction *layer = AUTORELEASE([self new]);
  layer->_trackID = [track trackID];
  return layer;
}

- (BOOL) getOpacityRampForTime: (CMTime)time
                 startOpacity: (float *)start
                   endOpacity: (float *)end
                    timeRange: (CMTimeRange *)range
{
  if (!AVTimeIsNumeric(time))
    return NO;
  for (NSDictionary *entry in [_ramps reverseObjectEnumerator])
    {
      CMTimeRange r;
      [[entry objectForKey: @"range"] getValue:&r];
      double t = CMTimeGetSeconds(time) - CMTimeGetSeconds(r.start);
      if (t < 0
          || (AVTimeIsNumeric(r.duration) && t >= CMTimeGetSeconds(r.duration)))
        continue;
      if (start)
        *start = [[entry objectForKey: @"start"] floatValue];
      if (end)
        *end = [[entry objectForKey: @"end"] floatValue];
      if (range)
        *range = r;
      return YES;
    }
  return NO;
}

- (float) opacityAtTime: (CMTime)time
{
  float a, b;
  CMTimeRange r;
  if (![self getOpacityRampForTime: time
                      startOpacity:&a
                        endOpacity:&b
                         timeRange:&r])
    return 1;
  return AVTimeIsNumeric(r.duration)
           ? a
               + (b - a) * (CMTimeGetSeconds(time) - CMTimeGetSeconds(r.start))
                   / CMTimeGetSeconds(r.duration)
           : a;
}

- (void) dealloc
{
  RELEASE(_ramps);
  DEALLOC
}

@end
#endif
