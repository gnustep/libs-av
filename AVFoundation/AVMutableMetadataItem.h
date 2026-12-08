/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVMutableMetadataItem_h_GNUSTEP_INCLUDE
#define _AVMutableMetadataItem_h_GNUSTEP_INCLUDE

#import <AVFoundation/AVMetadataItem.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVMutableMetadataItem : AVMetadataItem

/**
 * Returns an autoreleased mutable metadata item.
 */
+ (id) metadataItem;

/**
 * Sets the metadata key to <var>key</var>.
 */
- (void) setKey: (id)key;

/**
 * Sets the metadata key namespace to <var>keySpace</var>.
 */
- (void) setKeySpace: (NSString *)keySpace;

/**
 * Sets the metadata value to <var>value</var>.
 */
- (void) setValue: (id)value;

@end

#endif

#endif
