/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVMetadataBodyObject_h_GNUSTEP_INCLUDE
#define _AVMetadataBodyObject_h_GNUSTEP_INCLUDE

#import <AVFoundation/AVMetadataObject.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVMetadataBodyObject : AVMetadataObject
{
  NSInteger _bodyID;
}

/**
 * Returns the identifier assigned to the detected body.
 */
- (NSInteger) bodyID;

@end

#endif

#endif
