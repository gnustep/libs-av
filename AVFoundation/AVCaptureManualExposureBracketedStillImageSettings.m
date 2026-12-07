/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVCaptureManualExposureBracketedStillImageSettings.h>
#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVCaptureManualExposureBracketedStillImageSettings

+ (id) manualExposureSettingsWithExposureDuration: (CMTime)duration
                                             ISO: (float)ISO
{
  AVCaptureManualExposureBracketedStillImageSettings *settings;

  settings = AUTORELEASE([[self alloc] init]);
  settings->_exposureDuration = duration;
  settings->_ISO = ISO;
  return settings;
}

- (CMTime) exposureDuration
{
  return _exposureDuration;
}

- (float) ISO
{
  return _ISO;
}

@end

#endif
