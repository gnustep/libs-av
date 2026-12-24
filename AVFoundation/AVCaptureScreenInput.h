/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVCaptureScreenInput_h_GNUSTEP_INCLUDE
#define _AVCaptureScreenInput_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>
#import <AVFoundation/AVCaptureInput.h>
#import <AVFoundation/AVTime.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)
@class GSAVSampleBuffer;

@interface AVCaptureScreenInput : AVCaptureInput
{
  unsigned _displayID;
  CMTime _minFrameDuration;
}
@property (nonatomic, readonly) unsigned displayID;
@property (nonatomic, assign) CMTime minFrameDuration;

- (id) init;

- (id) initWithDisplayID: (unsigned)displayID;

- (GSAVSampleBuffer *) copySampleBufferAtTime: (CMTime)time;
@end
#endif
#endif
