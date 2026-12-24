/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVSampleBufferDisplayLayer_h_GNUSTEP_INCLUDE
#define _AVSampleBufferDisplayLayer_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>
#import <AVFoundation/AVTime.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)
@class AVSampleBufferVideoRenderer;
@class GSAVSampleBuffer;

@interface AVSampleBufferDisplayLayer : NSObject
{
  AVSampleBufferVideoRenderer *_sampleBufferRenderer;
}
@property (nonatomic, readonly) AVSampleBufferVideoRenderer *sampleBufferRenderer;

- (id) init;

- (BOOL) enqueueSampleBuffer: (GSAVSampleBuffer *)sample;

- (BOOL) isReadyForMoreMediaData;

- (GSAVSampleBuffer *) displayedSampleBuffer;

- (void) displayAtTime: (CMTime)time;

- (void) flush;

- (void) flushAndRemoveImage;
@end
#endif
#endif
