/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVCaptureDeviceInput_h_GNUSTEP_INCLUDE
#define _AVCaptureDeviceInput_h_GNUSTEP_INCLUDE

#import <AVFoundation/AVCaptureInput.h>
#import <Foundation/NSError.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVCaptureDeviceInput : AVCaptureInput

/**
 * Returns nil and supplies an unsupported-backend error through
 * <var>error</var> when non-NULL; device capture is not implemented.
 */
+ (id) deviceInputWithDevice: (id)device error: (NSError **)error;

/**
 * Returns nil and supplies an unsupported-backend error through
 * <var>error</var> when non-NULL; device capture is not implemented.
 */
- (id) initWithDevice: (id)device error: (NSError **)error;

@end

#endif

#endif
