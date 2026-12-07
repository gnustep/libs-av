/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVAssetReaderTrackOutput_h_GNUSTEP_INCLUDE
#define _AVAssetReaderTrackOutput_h_GNUSTEP_INCLUDE

#import <AVFoundation/AVAssetReaderOutput.h>
#import <Foundation/Foundation.h>
#import <AVFoundation/AVAssetTrack.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVAssetReaderTrackOutput : AVAssetReaderOutput

/** Unavailable until a media processing backend is integrated. */
- (id) init;
+ (id) assetReaderTrackOutputWithTrack: (AVAssetTrack *)track
                       outputSettings: (NSDictionary *)settings;
- (id) initWithTrack: (AVAssetTrack *)track
     outputSettings: (NSDictionary *)settings;
@end

#endif

#endif
