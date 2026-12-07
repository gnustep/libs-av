/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVAssetExportSession_h_GNUSTEP_INCLUDE
#define _AVAssetExportSession_h_GNUSTEP_INCLUDE

#import <Foundation/NSObject.h>
#import <Foundation/Foundation.h>
#import <AVFoundation/AVAsset.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVAssetExportSession : NSObject

/** Unavailable until a media processing backend is integrated. */
- (id) init;
+ (NSArray *) allExportPresets;
+ (NSArray *) exportPresetsCompatibleWithAsset: (AVAsset *)asset;
- (id) initWithAsset: (AVAsset *)asset presetName: (NSString *)preset;
@end

#endif

#endif
