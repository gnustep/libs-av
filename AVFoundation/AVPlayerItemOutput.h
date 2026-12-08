/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVPlayerItemOutput_h_GNUSTEP_INCLUDE
#define _AVPlayerItemOutput_h_GNUSTEP_INCLUDE

#import <Foundation/NSObject.h>
#import <AVFoundation/AVTime.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVPlayerItemOutput : NSObject
{
  BOOL _suppressesPlayerRendering;
}

/**
 * Converts host time in seconds to item time. Currently returns
 * kCMTimeInvalid because no time mapping is available.
 */
- (CMTime) itemTimeForHostTime: (NSTimeInterval)hostTime;

/**
 * Converts a Mach absolute timestamp to item time. Currently returns
 * kCMTimeInvalid because no time mapping is available.
 */
- (CMTime) itemTimeForMachAbsoluteTime: (int64_t)absoluteTime;

/**
 * Returns the stored preference for suppressing the player's own rendering.
 */
- (BOOL) suppressesPlayerRendering;

/**
 * Sets the preference for suppressing player rendering to <var>value</var>.
 */
- (void) setSuppressesPlayerRendering: (BOOL)value;

@end

#endif

#endif
