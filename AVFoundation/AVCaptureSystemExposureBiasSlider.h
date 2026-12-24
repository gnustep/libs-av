/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVCaptureSystemExposureBiasSlider_h_GNUSTEP_INCLUDE
#define _AVCaptureSystemExposureBiasSlider_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>
#import <AVFoundation/AVCaptureSlider.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)
@class AVCaptureDevice;

@interface AVCaptureSystemExposureBiasSlider : AVCaptureSlider
{
  AVCaptureDevice *_device;
}
@property (nonatomic, readonly) AVCaptureDevice *device;

- (id) init;

- (id) initWithDevice: (AVCaptureDevice *)device;
@end
#endif
#endif
