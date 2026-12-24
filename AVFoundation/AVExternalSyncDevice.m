/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVExternalSyncDevice.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVExternalSyncDevice
@synthesize referenceTime = _referenceTime;
@synthesize hostTime = _hostTime;

- (void) synchronizeToTime: (CMTime)time hostTime: (double)hostTime
{
  if (AVTimeIsNumeric(time) && isfinite(hostTime))
    {
      _referenceTime = time;
      _hostTime = hostTime;
    }
}

- (CMTime) timeForHostTime: (double)hostTime
{
  if (!AVTimeIsNumeric(_referenceTime) || !isfinite(hostTime))
    return kCMTimeInvalid;
  return CMTimeMakeWithSeconds(
    CMTimeGetSeconds(_referenceTime) + hostTime - _hostTime, 10000);
}

@end
#endif
