/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVAssetImageGenerator_h_GNUSTEP_INCLUDE
#define _AVAssetImageGenerator_h_GNUSTEP_INCLUDE

#import <Foundation/NSObject.h>
#import <Foundation/Foundation.h>
#import <AVFoundation/AVAsset.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVAssetImageGenerator : NSObject

/** Unavailable until a media processing backend is integrated. */
- (id) init;
+ (id) assetImageGeneratorWithAsset: (AVAsset *)asset;
- (id) initWithAsset: (AVAsset *)asset;
@end

#endif

#endif
