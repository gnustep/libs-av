/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVAssetReaderVideoCompositionOutput_h_GNUSTEP_INCLUDE
#define _AVAssetReaderVideoCompositionOutput_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>
#import <AVFoundation/AVAssetReaderTrackOutput.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)
@class AVVideoComposition;

@interface AVAssetReaderVideoCompositionOutput : AVAssetReaderTrackOutput
{
  NSArray *_videoTracks;
  AVVideoComposition *_videoComposition;
}
@property (nonatomic, readonly) NSArray *videoTracks;
@property (nonatomic, retain) AVVideoComposition *videoComposition;

+ (id) assetReaderVideoCompositionOutputWithVideoTracks: (NSArray *)tracks
                                         videoSettings: (NSDictionary *)settings;

- (id) initWithVideoTracks: (NSArray *)tracks
            videoSettings: (NSDictionary *)settings;

- (NSDictionary *) videoSettings;
@end
#endif
#endif
