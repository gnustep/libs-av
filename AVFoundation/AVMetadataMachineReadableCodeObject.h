/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVMetadataMachineReadableCodeObject_h_GNUSTEP_INCLUDE
#define _AVMetadataMachineReadableCodeObject_h_GNUSTEP_INCLUDE

#import <AVFoundation/AVMetadataObject.h>
#import <Foundation/NSArray.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVMetadataMachineReadableCodeObject : AVMetadataObject
{
  NSArray * _corners;
  NSString * _stringValue;
}

/**
 * Returns the detected code's corner points.
 */
- (NSArray *) corners;

/**
 * Returns the value as a string when a string representation is available.
 */
- (NSString *) stringValue;

@end

#endif

#endif
