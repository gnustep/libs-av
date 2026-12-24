/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVCaptureSystemZoomSlider.h>
#import <AVFoundation/AVCaptureDevice.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVCaptureSystemZoomSlider
@synthesize device = _device;

- (id) init
{
  return [self initWithDevice: nil];
}

- (id) initWithDevice: (AVCaptureDevice *)device
{
  if ((self = [super initWithLocalizedTitle: @"Zoom"
                                 symbolName: nil
                                   minValue: 1
                                   maxValue: 10]))
    {
      ASSIGN(_device, device);
      [self setValue: 1];
    }
  return self;
}

- (void) dealloc
{
  RELEASE(_device);
  DEALLOC
}

@end
#endif
