/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVCaptureSpatialAudioMetadataSampleGenerator_h_GNUSTEP_INCLUDE
#define _AVCaptureSpatialAudioMetadataSampleGenerator_h_GNUSTEP_INCLUDE

#import <Foundation/NSObject.h>
#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVCaptureSpatialAudioMetadataSampleGenerator : NSObject

/** Unavailable until a camera capture backend is integrated. */
- (id) init;
@end

#endif

#endif
