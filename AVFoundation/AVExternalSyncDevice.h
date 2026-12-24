/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVExternalSyncDevice_h_GNUSTEP_INCLUDE
#define _AVExternalSyncDevice_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>
#import <AVFoundation/AVTime.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVExternalSyncDevice : NSObject
{
  CMTime _referenceTime;
  double _hostTime;
}
@property (nonatomic, readonly) CMTime referenceTime;
@property (nonatomic, readonly) double hostTime;

- (void) synchronizeToTime: (CMTime)time hostTime: (double)hostTime;

- (CMTime) timeForHostTime: (double)hostTime;
@end
#endif
#endif
