/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVSampleBufferVideoRenderer_h_GNUSTEP_INCLUDE
#define _AVSampleBufferVideoRenderer_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>
#import <AVFoundation/AVTime.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)
@class GSAVSampleBuffer;

@interface AVSampleBufferVideoRenderer : NSObject
{
  NSMutableArray *_queue;
  BOOL _synchronized;
  GSAVSampleBuffer *_currentSampleBuffer;
}
@property (nonatomic, readonly) GSAVSampleBuffer *currentSampleBuffer;

- (id) init;

- (BOOL) enqueueSampleBuffer: (GSAVSampleBuffer *)sample;

- (BOOL) isReadyForMoreMediaData;

- (void) displayAtTime: (CMTime)time;

- (void) flush;
@end
#endif
#endif
