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

@class AVCaptureDevice;
@interface AVCaptureDeviceInput : AVCaptureInput
{
  AVCaptureDevice *_device;
  unsigned int _captureID;
  int64_t _frames;
}

+ (id) deviceInputWithDevice: (id)device error: (NSError **)error;

- (id) initWithDevice: (id)device error: (NSError **)error;

- (AVCaptureDevice *) device;
@end

#endif

#endif
