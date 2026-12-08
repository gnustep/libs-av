/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVCaptureOutput_h_GNUSTEP_INCLUDE
#define _AVCaptureOutput_h_GNUSTEP_INCLUDE

#import <Foundation/NSObject.h>
#import <Foundation/NSArray.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVCaptureOutput : NSObject
{
  NSArray * _connections;
}

/**
 * Returns the capture connection for <var>mediaType</var>. Currently
 * returns nil because no capture backend is available.
 */
- (id) connectionWithMediaType: (NSString *)mediaType;

/**
 * Returns the output's capture connections. The base implementation returns
 * an empty array.
 */
- (NSArray *) connections;

@end

#endif

#endif
