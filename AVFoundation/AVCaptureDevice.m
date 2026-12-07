/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVCaptureDevice.h>
#import <Foundation/Foundation.h>
#import "AVBackendPrivate.h"

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVCaptureDevice

+ (NSArray *) devices
{
  return [NSArray array];
}

+ (NSArray *) devicesWithMediaType: (NSString *)mediaType
{
  return [NSArray array];
}

+ (id) defaultDeviceWithMediaType: (NSString *)mediaType
{
  return nil;
}

- (id) init
{
  RELEASE(self);
  AVRaiseUnsupportedBackend(@"Capture device creation");
  return nil;
}

@end

#endif
