/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVCaptureDeviceDiscoverySession_h_GNUSTEP_INCLUDE
#define _AVCaptureDeviceDiscoverySession_h_GNUSTEP_INCLUDE

#import <Foundation/NSObject.h>
#import <Foundation/NSArray.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVCaptureDeviceDiscoverySession : NSObject
{
  NSArray * _devices;
}

/**
 * Returns an autoreleased discovery session for the requested device types,
 * media type, and position. Pass no type filter and position zero to
 * discover available audio inputs.
 */
+ (id) discoverySessionWithDeviceTypes: (NSArray *)deviceTypes
                            mediaType: (NSString *)mediaType
                             position: (NSInteger)position;

/**
 * Returns the snapshot of available capture devices.
 */
- (NSArray *) devices;

@end

#endif

#endif
