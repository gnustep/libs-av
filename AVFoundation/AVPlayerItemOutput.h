/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVPlayerItemOutput_h_GNUSTEP_INCLUDE
#define _AVPlayerItemOutput_h_GNUSTEP_INCLUDE

#import <Foundation/NSObject.h>
#import <AVFoundation/AVTime.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVPlayerItemOutput : NSObject
{
  BOOL _suppressesPlayerRendering;
}

- (CMTime) itemTimeForHostTime: (NSTimeInterval)hostTime;
- (CMTime) itemTimeForMachAbsoluteTime: (int64_t)absoluteTime;
- (BOOL) suppressesPlayerRendering;
- (void) setSuppressesPlayerRendering: (BOOL)value;

@end

#endif

#endif
