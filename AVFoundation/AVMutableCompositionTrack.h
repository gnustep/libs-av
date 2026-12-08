/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVMutableCompositionTrack_h_GNUSTEP_INCLUDE
#define _AVMutableCompositionTrack_h_GNUSTEP_INCLUDE

#import <AVFoundation/AVCompositionTrack.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVMutableCompositionTrack : AVCompositionTrack

/**
 * Sets the composition track segments to <var>segments</var>.
 */
- (void) setSegments: (NSArray *)segments;

@end

#endif

#endif
