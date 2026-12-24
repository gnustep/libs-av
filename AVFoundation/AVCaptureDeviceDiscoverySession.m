/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVCaptureDeviceDiscoverySession.h>
#import <Foundation/Foundation.h>
#import "AVCaptureDevice.h"

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVCaptureDeviceDiscoverySession

- (id) init
{
  self = [super init];
  if (self != nil)
    {
      _devices = [[NSArray alloc] init];
    }
  return self;
}

- (NSArray *) devices
{
  return _devices;
}

- (void) dealloc
{
  RELEASE(_devices);
  DEALLOC
}

+ (id) discoverySessionWithDeviceTypes: (NSArray *)deviceTypes
                            mediaType: (NSString *)mediaType
                             position: (NSInteger)position
{
  AVCaptureDeviceDiscoverySession *session = AUTORELEASE([[self alloc] init]);
  if (position == 0 && [deviceTypes count] == 0)
    ASSIGNCOPY(session->_devices, mediaType
      ? [AVCaptureDevice devicesWithMediaType: mediaType]
      : [AVCaptureDevice devices]);
  return session;
}

@end

#endif
