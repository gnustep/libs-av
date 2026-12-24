/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVCaptureDevice.h>
#import <Foundation/Foundation.h>
#import "AVAudioSession.h"
#import "AVMediaFormat.h"

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)
@implementation AVCaptureDevice

+ (NSArray *) devices
{
  NSMutableArray *devices = [NSMutableArray array];
  for (NSString *name in [[AVAudioSession sharedInstance] availableInputs])
    {
      AVCaptureDevice *device = AUTORELEASE([self new]);
      device->_localizedName = [name copy];
      [devices addObject: device];
    }
  return devices;
}

+ (NSArray *) devicesWithMediaType: (NSString *)mediaType
{
  return [mediaType isEqual: AVMediaTypeAudio] ? [self devices] : [NSArray array];
}

+ (id) defaultDeviceWithMediaType: (NSString *)mediaType
{
  return [[self devicesWithMediaType: mediaType] firstObject];
}

- (NSString *) localizedName
{
  return _localizedName;
}

- (BOOL) hasMediaType: (NSString *)mediaType
{
  return _localizedName && [mediaType isEqual: AVMediaTypeAudio];
}

- (void) dealloc
{
  RELEASE(_localizedName);
  DEALLOC
}
@end

#endif
