/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVCaptureManualExposureBracketedStillImageSettings_h_GNUSTEP_INCLUDE
#define _AVCaptureManualExposureBracketedStillImageSettings_h_GNUSTEP_INCLUDE

#import <AVFoundation/AVCaptureBracketedStillImageSettings.h>
#import <AVFoundation/AVTime.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVCaptureManualExposureBracketedStillImageSettings :
  AVCaptureBracketedStillImageSettings
{
  CMTime _exposureDuration;
  float _ISO;
}

/**
 * Returns autoreleased bracket settings with the supplied exposure duration
 * and ISO sensitivity.
 */
+ (id) manualExposureSettingsWithExposureDuration: (CMTime)duration
                                             ISO: (float)ISO;

/**
 * Returns the manual exposure duration.
 */
- (CMTime) exposureDuration;

/**
 * Returns the manual exposure sensitivity in ISO units.
 */
- (float) ISO;

@end

#endif

#endif
