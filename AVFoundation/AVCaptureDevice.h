/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVCaptureDevice_h_GNUSTEP_INCLUDE
#define _AVCaptureDevice_h_GNUSTEP_INCLUDE

#import <Foundation/NSObject.h>
#import <Foundation/NSArray.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVCaptureDevice : NSObject

/**
 * Returns the available capture devices. Currently returns an empty array
 * because no capture backend is available.
 */
+ (NSArray *) devices;

/**
 * Returns capture devices for <var>mediaType</var>. Currently returns an
 * empty array because no capture backend is available.
 */
+ (NSArray *) devicesWithMediaType: (NSString *)mediaType;

/**
 * Returns the default capture device for <var>mediaType</var>. Currently
 * returns nil because no capture backend is available.
 */
+ (id) defaultDeviceWithMediaType: (NSString *)mediaType;

@end

#endif

#endif
