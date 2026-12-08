/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVAssetPlaybackAssistant_h_GNUSTEP_INCLUDE
#define _AVAssetPlaybackAssistant_h_GNUSTEP_INCLUDE

#import <Foundation/NSObject.h>
#import <Foundation/Foundation.h>
#import <AVFoundation/AVAsset.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVAssetPlaybackAssistant : NSObject

/** Unavailable until a media processing backend is integrated. */
- (id) init;

/**
 * Returns nil because playback assistance for <var>asset</var> is not
 * implemented.
 */
+ (id) assetPlaybackAssistantWithAsset: (AVAsset *)asset;

@end

#endif

#endif
