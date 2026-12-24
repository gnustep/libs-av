/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVMutableVideoCompositionLayerInstruction_h_GNUSTEP_INCLUDE
#define _AVMutableVideoCompositionLayerInstruction_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>
#import <AVFoundation/AVVideoCompositionLayerInstruction.h>
#import <AVFoundation/AVTime.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVMutableVideoCompositionLayerInstruction
    : AVVideoCompositionLayerInstruction

+ (id) videoCompositionLayerInstruction;

- (void) setTrackID: (CMPersistentTrackID)trackID;

- (void) setOpacity: (float)value atTime: (CMTime)time;

- (void) setOpacityRampFromStartOpacity: (float)start
                          toEndOpacity: (float)end
                             timeRange: (CMTimeRange)range;
@end
#endif
#endif
