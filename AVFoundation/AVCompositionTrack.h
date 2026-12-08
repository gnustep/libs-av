/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVCompositionTrack_h_GNUSTEP_INCLUDE
#define _AVCompositionTrack_h_GNUSTEP_INCLUDE

#import <AVFoundation/AVAssetTrack.h>
#import <Foundation/NSArray.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVCompositionTrack : AVAssetTrack
{
  NSArray * _segments;
}

/**
 * Returns the track's composition segments.
 */
- (NSArray *) segments;

@end

#endif

#endif
