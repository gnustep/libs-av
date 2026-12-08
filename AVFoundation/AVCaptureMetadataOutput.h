/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVCaptureMetadataOutput_h_GNUSTEP_INCLUDE
#define _AVCaptureMetadataOutput_h_GNUSTEP_INCLUDE

#import <AVFoundation/AVCaptureOutput.h>
#import <Foundation/NSArray.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVCaptureMetadataOutput : AVCaptureOutput
{
  NSArray * _metadataObjectTypes;
}

/**
 * Returns the requested types of metadata objects to capture.
 */
- (NSArray *) metadataObjectTypes;

/**
 * Sets the requested metadata object types to <var>value</var>.
 */
- (void) setMetadataObjectTypes: (NSArray *)value;

@end

#endif

#endif
