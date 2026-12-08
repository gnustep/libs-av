/* Copyright (C) 2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVAssetCachePrivate_h_GNUSTEP_INCLUDE
#define _AVAssetCachePrivate_h_GNUSTEP_INCLUDE

#import <AVFoundation/AVAssetCache.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVAssetCache (Private)

/**
 * Initializes a local cache record with <var>URL</var> and the offline
 * <var>playable</var> flag.
 */
- (id) _initWithURL: (NSURL *)URL playable: (BOOL)playable;

@end

#endif

#endif
