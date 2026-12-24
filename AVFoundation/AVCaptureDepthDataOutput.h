/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVCaptureDepthDataOutput_h_GNUSTEP_INCLUDE
#define _AVCaptureDepthDataOutput_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>
#import <AVFoundation/AVCaptureOutput.h>
#import <AVFoundation/AVTime.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)
@class AVDepthData;

@interface AVCaptureDepthDataOutput : AVCaptureOutput
{
  AVDepthData *_depthData;
  CMTime _timestamp;
}
@property (nonatomic, readonly) AVDepthData *depthData;
@property (nonatomic, readonly) CMTime timestamp;

- (BOOL) appendDepthData: (AVDepthData *)data timestamp: (CMTime)time;
@end
#endif
#endif
