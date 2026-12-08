/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVCaptureVideoDataOutput_h_GNUSTEP_INCLUDE
#define _AVCaptureVideoDataOutput_h_GNUSTEP_INCLUDE

#import <AVFoundation/AVCaptureOutput.h>
#import <Foundation/NSDictionary.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVCaptureVideoDataOutput : AVCaptureOutput
{
  NSDictionary * _videoSettings;
}

/**
 * Returns the video output settings dictionary.
 */
- (NSDictionary *) videoSettings;

/**
 * Sets the video output settings dictionary to <var>value</var>.
 */
- (void) setVideoSettings: (NSDictionary *)value;

@end

#endif

#endif
