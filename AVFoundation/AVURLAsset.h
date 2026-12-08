/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVURLAsset_h_GNUSTEP_INCLUDE
#define _AVURLAsset_h_GNUSTEP_INCLUDE

#import <AVFoundation/AVAsset.h>
#import <Foundation/NSDictionary.h>

@class AVAssetCache;

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVURLAsset : AVAsset
{
  AVAssetCache *_assetCache;
}

/**
 * Returns the supported audiovisual filename extensions.
 */
+ (NSArray *) audiovisualTypes;

/**
 * Returns the supported audiovisual MIME types.
 */
+ (NSArray *) audiovisualMIMETypes;

/**
 * Returns YES if the MIME type portion of <var>extendedMIMEType</var> is
 * supported. Parameters after the semicolon are ignored.
 */
+ (BOOL) isPlayableExtendedMIMEType: (NSString *)extendedMIMEType;

/**
 * Initializes an asset retaining <var>URL</var> and synchronously inspects
 * available media for tracks, duration, and metadata. The
 * <var>options</var> argument is currently ignored. Inspect -isPlayable to
 * determine playability.
 */
- (id) initWithURL: (NSURL *)URL options: (NSDictionary *)options;

/**
 * Returns the source URL.
 */
- (NSURL *) URL;
/** Returns the local file cache, or nil when no local media is available. */
- (AVAssetCache *) assetCache;

@end

#endif

#endif
