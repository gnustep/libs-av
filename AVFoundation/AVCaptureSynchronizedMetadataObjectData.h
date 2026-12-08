/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVCaptureSynchronizedMetadataObjectData_h_GNUSTEP_INCLUDE
#define _AVCaptureSynchronizedMetadataObjectData_h_GNUSTEP_INCLUDE

#import <AVFoundation/AVCaptureSynchronizedData.h>
#import <Foundation/NSArray.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVCaptureSynchronizedMetadataObjectData : AVCaptureSynchronizedData
{
  NSArray * _metadataObjects;
}

/**
 * Returns the synchronized metadata objects.
 */
- (NSArray *) metadataObjects;

@end

#endif

#endif
