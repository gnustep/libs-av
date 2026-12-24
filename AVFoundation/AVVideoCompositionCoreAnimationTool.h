/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVVideoCompositionCoreAnimationTool_h_GNUSTEP_INCLUDE
#define _AVVideoCompositionCoreAnimationTool_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)
@class GSAVSampleBuffer;

@interface AVVideoCompositionCoreAnimationTool : NSObject
{
  GSAVSampleBuffer *_overlay;
  float _opacity;
}
@property (nonatomic, retain) GSAVSampleBuffer *overlay;
@property (nonatomic, assign) float opacity;

- (id) init;

- (GSAVSampleBuffer *) compositeFrame: (GSAVSampleBuffer *)frame;
@end
#endif
#endif
