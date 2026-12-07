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

+ (NSArray *) audiovisualTypes;
+ (NSArray *) audiovisualMIMETypes;
+ (BOOL) isPlayableExtendedMIMEType: (NSString *)extendedMIMEType;

- (id) initWithURL: (NSURL *)URL options: (NSDictionary *)options;
- (NSURL *) URL;
/** Returns the local file cache, or nil when no local media is available. */
- (AVAssetCache *) assetCache;

@end

#endif

#endif
