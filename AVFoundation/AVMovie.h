/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVMovie_h_GNUSTEP_INCLUDE
#define _AVMovie_h_GNUSTEP_INCLUDE

#import <AVFoundation/AVAsset.h>
#import <AVFoundation/AVURLAsset.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVMovie : AVAsset
{
  AVURLAsset * _sourceAsset;
}

/**
 * Returns an autoreleased movie initialized with <var>URL</var> and
 * <var>options</var>.
 */
+ (id) movieWithURL: (NSURL *)URL options: (NSDictionary *)options;

/**
 * Initializes a movie backed by a URL asset created with <var>URL</var> and
 * <var>options</var>, adopting its tracks, metadata, duration, and
 * playability.
 */
- (id) initWithURL: (NSURL *)URL options: (NSDictionary *)options;

/**
 * Returns the source URL.
 */
- (NSURL *) URL;

@end

#endif

#endif
