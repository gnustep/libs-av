/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVVideoCompositionLayerInstruction_h_GNUSTEP_INCLUDE
#define _AVVideoCompositionLayerInstruction_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>
#import <AVFoundation/AVTime.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)
@class AVAssetTrack;

@interface AVVideoCompositionLayerInstruction : NSObject
{
  NSMutableArray *_ramps;
  CMPersistentTrackID _trackID;
}
@property (nonatomic, readonly) CMPersistentTrackID trackID;

- (id) init;

+ (id) videoCompositionLayerInstructionWithAssetTrack: (AVAssetTrack *)track;

- (BOOL) getOpacityRampForTime: (CMTime)time
                 startOpacity: (float *)start
                   endOpacity: (float *)end
                    timeRange: (CMTimeRange *)range;

- (float) opacityAtTime: (CMTime)time;
@end
#endif
#endif
