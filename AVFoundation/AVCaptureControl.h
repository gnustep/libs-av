/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVCaptureControl_h_GNUSTEP_INCLUDE
#define _AVCaptureControl_h_GNUSTEP_INCLUDE

#import <Foundation/NSObject.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVCaptureControl : NSObject
{
  BOOL _enabled;
}

/**
 * Returns YES if the receiver is enabled.
 */
- (BOOL) isEnabled;

/**
 * Sets the enabled state to <var>enabled</var>.
 */
- (void) setEnabled: (BOOL)enabled;

@end

#endif

#endif
