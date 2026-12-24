/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVCaptureSynchronizedSampleBufferData_h_GNUSTEP_INCLUDE
#define _AVCaptureSynchronizedSampleBufferData_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>
#import <AVFoundation/AVCaptureSynchronizedData.h>
#import <AVFoundation/AVTime.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)
@class GSAVSampleBuffer;

@interface AVCaptureSynchronizedSampleBufferData : AVCaptureSynchronizedData
{
  GSAVSampleBuffer *_sampleBuffer;
}
@property (nonatomic, readonly) GSAVSampleBuffer *sampleBuffer;

- (id) initWithSampleBuffer: (GSAVSampleBuffer *)data timestamp: (CMTime)timestamp;

- (BOOL) sampleBufferWasDropped;
@end
#endif
#endif
