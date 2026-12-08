/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVMutableVideoComposition_h_GNUSTEP_INCLUDE
#define _AVMutableVideoComposition_h_GNUSTEP_INCLUDE

#import <AVFoundation/AVVideoComposition.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVMutableVideoComposition : AVVideoComposition

/**
 * Returns an autoreleased mutable video composition.
 */
+ (id) videoComposition;

/**
 * Sets the video composition instructions to <var>instructions</var>.
 */
- (void) setInstructions: (NSArray *)instructions;

/**
 * Sets the video frame duration to <var>duration</var>.
 */
- (void) setFrameDuration: (CMTime)duration;

/**
 * Sets the video output dimensions to <var>size</var>.
 */
- (void) setRenderSize: (NSSize)size;

/**
 * Sets the video rendering scale factor to <var>scale</var>.
 */
- (void) setRenderScale: (float)scale;

@end

#endif

#endif
