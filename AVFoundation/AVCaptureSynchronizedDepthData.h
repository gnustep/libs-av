/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVCaptureSynchronizedDepthData_h_GNUSTEP_INCLUDE
#define _AVCaptureSynchronizedDepthData_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>
#import <AVFoundation/AVCaptureSynchronizedData.h>
#import <AVFoundation/AVTime.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)
@class AVDepthData;

@interface AVCaptureSynchronizedDepthData : AVCaptureSynchronizedData
{
  AVDepthData *_depthData;
}
@property (nonatomic, readonly) AVDepthData *depthData;

- (id) initWithDepthData: (AVDepthData *)data timestamp: (CMTime)timestamp;

- (BOOL) depthDataWasDropped;
@end
#endif
#endif
