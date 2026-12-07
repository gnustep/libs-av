/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVCaptureAutoExposureBracketedStillImageSettings.h>
#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVCaptureAutoExposureBracketedStillImageSettings

+ (id) autoExposureSettingsWithExposureTargetBias: (float)bias
{
  AVCaptureAutoExposureBracketedStillImageSettings *settings;

  settings = AUTORELEASE([[self alloc] init]);
  settings->_exposureTargetBias = bias;
  return settings;
}

- (float) exposureTargetBias
{
  return _exposureTargetBias;
}

@end

#endif
