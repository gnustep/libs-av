/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVSampleBufferRenderSynchronizer_h_GNUSTEP_INCLUDE
#define _AVSampleBufferRenderSynchronizer_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>
#import <AVFoundation/AVTime.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVSampleBufferRenderSynchronizer : NSObject
{
  NSTimer *_timer;
  NSMutableArray *_renderers;
  CMTime _base;
  double _anchor;
  float _rate;
}
@property (nonatomic, readonly) float rate;

- (id) init;

- (NSArray *) renderers;

- (void) addRenderer: (id)renderer;

- (void) removeRenderer: (id)renderer;

- (void) setRate: (float)rate time: (CMTime)time;

- (void) setRate: (float)rate;

- (CMTime) currentTime;
@end
#endif
#endif
