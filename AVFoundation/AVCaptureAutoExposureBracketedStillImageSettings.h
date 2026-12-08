/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVCaptureAutoExposureBracketedStillImageSettings_h_GNUSTEP_INCLUDE
#define _AVCaptureAutoExposureBracketedStillImageSettings_h_GNUSTEP_INCLUDE

#import <AVFoundation/AVCaptureBracketedStillImageSettings.h>
#import <AVFoundation/AVTime.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVCaptureAutoExposureBracketedStillImageSettings :
  AVCaptureBracketedStillImageSettings
{
  float _exposureTargetBias;
}

/**
 * Returns autoreleased bracket settings with exposure target
 * <var>bias</var>.
 */
+ (id) autoExposureSettingsWithExposureTargetBias: (float)bias;

/**
 * Returns the exposure target bias in exposure value units.
 */
- (float) exposureTargetBias;

@end

#endif

#endif
