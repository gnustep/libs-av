/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVMutableVideoCompositionInstruction_h_GNUSTEP_INCLUDE
#define _AVMutableVideoCompositionInstruction_h_GNUSTEP_INCLUDE

#import <AVFoundation/AVVideoCompositionInstruction.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVMutableVideoCompositionInstruction : AVVideoCompositionInstruction

/**
 * Returns an autoreleased mutable video composition instruction.
 */
+ (id) videoCompositionInstruction;

/**
 * Sets the applicable time range to <var>range</var>.
 */
- (void) setTimeRange: (CMTimeRange)range;

/**
 * Sets the postprocessing preference to <var>enabled</var>.
 */
- (void) setEnablePostProcessing: (BOOL)enabled;

/**
 * Sets the video layer instructions to <var>instructions</var>.
 */
- (void) setLayerInstructions: (NSArray *)instructions;

@end

#endif

#endif
