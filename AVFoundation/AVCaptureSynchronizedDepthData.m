/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVCaptureSynchronizedDepthData.h>
#import <AVFoundation/AVDepthData.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVCaptureSynchronizedDepthData
@synthesize depthData = _depthData;

- (id) initWithDepthData: (AVDepthData *)data timestamp: (CMTime)timestamp
{
  if ((self = [super init]))
    {
      ASSIGN(_depthData, data);
      _timestamp = timestamp;
    }
  return self;
}

- (BOOL) depthDataWasDropped
{
  return _depthData == nil;
}

- (void) dealloc
{
  RELEASE(_depthData);
  DEALLOC
}

@end
#endif
