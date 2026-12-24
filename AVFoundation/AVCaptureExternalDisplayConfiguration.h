/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVCaptureExternalDisplayConfiguration_h_GNUSTEP_INCLUDE
#define _AVCaptureExternalDisplayConfiguration_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVCaptureExternalDisplayConfiguration : NSObject
{
  NSSize _displaySize;
  double _refreshRate;
}
@property (nonatomic, readonly) NSSize displaySize;
@property (nonatomic, readonly) double refreshRate;

- (id) initWithDisplaySize: (NSSize)size refreshRate: (double)rate;

- (NSRect) frameForVideoSize: (NSSize)size;
@end
#endif
#endif
