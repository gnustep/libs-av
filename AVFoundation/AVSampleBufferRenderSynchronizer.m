/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import "GSAVRunLoopTimer.h"
#import <AVFoundation/AVSampleBufferRenderSynchronizer.h>
#import <AVFoundation/AVSampleBufferAudioRenderer.h>
#import <AVFoundation/AVSampleBufferVideoRenderer.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVSampleBufferRenderSynchronizer
@synthesize rate = _rate;

- (id) init
{
  if ((self = [super init]))
    {
      _renderers = [NSMutableArray new];
      _base = kCMTimeZero;
    }
  return self;
}

- (NSArray *) renderers
{
  return AUTORELEASE([_renderers copy]);
}

- (void) addRenderer: (id)renderer
{
  if (!renderer || [_renderers containsObject: renderer])
    return;
  [_renderers addObject: renderer];
  [self currentTime];
}

- (void) removeRenderer: (id)renderer
{
  [_renderers removeObjectIdenticalTo: renderer];
}

- (void) setRate: (float)rate time: (CMTime)time
{
  if (!AVTimeIsNumeric(time) || !isfinite(rate) || rate < 0)
    return;
  [_timer invalidate];
  DESTROY(_timer);
  if (rate > 0)
    _timer = RETAIN([GSAVRunLoopTimer schedule: 1.0 / 60
                                        target: self
                                      selector: @selector(_advance:)]);
  _rate = rate;
  _base = time;
  _anchor = [[NSProcessInfo processInfo] systemUptime];
  [self currentTime];
}

- (void) setRate: (float)rate
{
  [self setRate: rate time: [self currentTime]];
}

- (void) _advance: (NSTimer *)timer
{
  [self currentTime];
}

- (CMTime) currentTime
{
  CMTime t = CMTimeMakeWithSeconds(
    CMTimeGetSeconds(_base)
      + _rate * ([[NSProcessInfo processInfo] systemUptime] - _anchor),
    10000);
  for (id r in _renderers)
    {
      if ([r respondsToSelector: @selector(displayAtTime:)])
        [r displayAtTime: t];
      if ([r isKindOfClass: [AVSampleBufferAudioRenderer class]])
        [r setPaused: _rate == 0];
    }
  return t;
}

- (void) dealloc
{
  [_timer invalidate];
  DESTROY(_timer);
  RELEASE(_renderers);
  DEALLOC
}

@end
#endif
