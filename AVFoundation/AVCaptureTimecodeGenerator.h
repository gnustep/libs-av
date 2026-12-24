/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVCaptureTimecodeGenerator_h_GNUSTEP_INCLUDE
#define _AVCaptureTimecodeGenerator_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>
#import <AVFoundation/AVTime.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVCaptureTimecodeGenerator : NSObject
{
  NSInteger _framesPerSecond;
}
@property (nonatomic, readonly) NSInteger framesPerSecond;

- (id) init;

- (id) initWithFramesPerSecond: (NSInteger)fps;

- (NSString *) timecodeForTime: (CMTime)time;
@end
#endif
#endif
