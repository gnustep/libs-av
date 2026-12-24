/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVCaptureDepthDataOutput.h>
#import <AVFoundation/AVDepthData.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVCaptureDepthDataOutput
@synthesize depthData = _depthData;
@synthesize timestamp = _timestamp;

- (BOOL) appendDepthData: (AVDepthData *)data timestamp: (CMTime)time
{
  if (![data depthDataMap] || !AVTimeIsNumeric(time))
    return NO;
  ASSIGN(_depthData, data);
  _timestamp = time;
  return YES;
}

- (void) dealloc
{
  RELEASE(_depthData);
  DEALLOC
}

@end
#endif
