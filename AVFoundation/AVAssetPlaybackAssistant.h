/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVAssetPlaybackAssistant_h_GNUSTEP_INCLUDE
#define _AVAssetPlaybackAssistant_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)
@class AVAsset;

@interface AVAssetPlaybackAssistant : NSObject
{
  AVAsset *_asset;
}
@property (nonatomic, readonly) AVAsset *asset;

+ (id) assetPlaybackAssistantWithAsset: (AVAsset *)asset;

- (BOOL) isPlayable;

- (NSArray *) playbackConfigurationOptions;
@end
#endif
#endif
