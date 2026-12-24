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
{
  NSString *_localizedName;
}
/** Audio input devices advertised by SDL. */

+ (NSArray *) devices;

+ (NSArray *) devicesWithMediaType: (NSString *)mediaType;

+ (id) defaultDeviceWithMediaType: (NSString *)mediaType;

- (NSString *) localizedName;

- (BOOL) hasMediaType: (NSString *)mediaType;
@end

#endif

#endif
