/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVPlayerItemVideoOutput.h>

@implementation AVPlayerItemVideoOutput
- (id) initWithPixelBufferAttributes: (NSDictionary *)attributes
{
  if ([attributes count]) { RELEASE(self); return nil; }
  return [self init];
}

- (void) _presentSample: (GSAVSampleBuffer *)sample atTime: (CMTime)time
{
  ASSIGN(_sample, sample);
  _availableFrom = time;
  _fresh = sample != nil;
}

- (BOOL) hasNewPixelBufferForItemTime: (CMTime)time
{
  return _fresh && AVTimeIsNumeric(time)
    && CMTimeGetSeconds(time) >= CMTimeGetSeconds(_availableFrom);
}

- (GSAVSampleBuffer *) copySampleBufferForItemTime: (CMTime)time
                               itemTimeForDisplay: (CMTime *)displayTime
{
  if (!_sample || !AVTimeIsNumeric(time)
      || CMTimeGetSeconds(time) < CMTimeGetSeconds(_availableFrom))
    return nil;
  _fresh = NO;
  if (displayTime) *displayTime = [_sample presentationTimeStamp];
  return RETAIN(_sample);
}

- (void) dealloc
{
  RELEASE(_sample);
  DEALLOC
}
@end
