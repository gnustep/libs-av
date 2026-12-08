/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVVideoCompositionInstruction_h_GNUSTEP_INCLUDE
#define _AVVideoCompositionInstruction_h_GNUSTEP_INCLUDE

#import <Foundation/NSObject.h>
#import <AVFoundation/AVTime.h>
#import <Foundation/NSArray.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVVideoCompositionInstruction : NSObject
{
  CMTimeRange _timeRange;
  BOOL _enablePostProcessing;
  NSArray * _layerInstructions;
}

/**
 * Returns the time range to which the receiver applies.
 */
- (CMTimeRange) timeRange;

/**
 * Returns YES if postprocessing is enabled for the instruction.
 */
- (BOOL) enablePostProcessing;

/**
 * Returns the layer instructions used to compose the video.
 */
- (NSArray *) layerInstructions;

@end

#endif

#endif
