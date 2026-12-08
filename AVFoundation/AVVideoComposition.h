/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVVideoComposition_h_GNUSTEP_INCLUDE
#define _AVVideoComposition_h_GNUSTEP_INCLUDE

#import <Foundation/NSObject.h>
#import <AVFoundation/AVTime.h>
#import <Foundation/NSArray.h>
#import <Foundation/NSGeometry.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVVideoComposition : NSObject
{
  NSArray * _instructions;
  CMTime _frameDuration;
  NSSize _renderSize;
  float _renderScale;
}

/**
 * Returns the video composition instructions in their stored order.
 */
- (NSArray *) instructions;

/**
 * Returns the duration of a composed video frame.
 */
- (CMTime) frameDuration;

/**
 * Returns the dimensions of the video composition output.
 */
- (NSSize) renderSize;

/**
 * Returns the rendering scale factor.
 */
- (float) renderScale;

@end

#endif

#endif
