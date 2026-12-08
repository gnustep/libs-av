/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVMutableMovie_h_GNUSTEP_INCLUDE
#define _AVMutableMovie_h_GNUSTEP_INCLUDE

#import <AVFoundation/AVMovie.h>
#import <AVFoundation/AVMediaDataStorage.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVMutableMovie : AVMovie
{
  AVMediaDataStorage * _defaultMediaDataStorage;
}

/**
 * Returns the default storage for newly written movie media.
 */
- (AVMediaDataStorage *) defaultMediaDataStorage;

/**
 * Sets the default movie media storage to <var>value</var>.
 */
- (void) setDefaultMediaDataStorage: (AVMediaDataStorage *)value;

@end

#endif

#endif
