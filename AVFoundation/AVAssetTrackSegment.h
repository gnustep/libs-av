/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVAssetTrackSegment_h_GNUSTEP_INCLUDE
#define _AVAssetTrackSegment_h_GNUSTEP_INCLUDE

#import <Foundation/NSObject.h>
#import <AVFoundation/AVTime.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVAssetTrackSegment : NSObject
{
  CMTimeMapping _timeMapping;
}

/**
 * Returns the mapping from source time to target time.
 */
- (CMTimeMapping) timeMapping;

/**
 * Returns YES if the segment represents empty time without source media.
 */
- (BOOL) isEmpty;

@end

#endif

#endif
