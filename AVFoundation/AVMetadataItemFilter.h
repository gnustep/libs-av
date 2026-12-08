/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVMetadataItemFilter_h_GNUSTEP_INCLUDE
#define _AVMetadataItemFilter_h_GNUSTEP_INCLUDE

#import <Foundation/NSObject.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVMetadataItemFilter : NSObject

/**
 * Returns an autoreleased metadata filter for sharing.
 */
+ (id) metadataItemFilterForSharing;

@end

#endif

#endif
