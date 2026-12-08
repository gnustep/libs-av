/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVMutableTimedMetadataGroup_h_GNUSTEP_INCLUDE
#define _AVMutableTimedMetadataGroup_h_GNUSTEP_INCLUDE

#import <AVFoundation/AVTimedMetadataGroup.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVMutableTimedMetadataGroup : AVTimedMetadataGroup

/**
 * Sets the metadata items to <var>items</var>.
 */
- (void) setItems: (NSArray *)items;

/**
 * Sets the applicable time range to <var>timeRange</var>.
 */
- (void) setTimeRange: (CMTimeRange)timeRange;

@end

#endif

#endif
