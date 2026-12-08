/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVMutableMovieTrack_h_GNUSTEP_INCLUDE
#define _AVMutableMovieTrack_h_GNUSTEP_INCLUDE

#import <AVFoundation/AVMovieTrack.h>
#import <AVFoundation/AVMediaDataStorage.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVMutableMovieTrack : AVMovieTrack
{
  AVMediaDataStorage * _mediaDataStorage;
}

/**
 * Returns the media storage associated with this movie track.
 */
- (AVMediaDataStorage *) mediaDataStorage;

/**
 * Sets the movie track media storage to <var>value</var>.
 */
- (void) setMediaDataStorage: (AVMediaDataStorage *)value;

@end

#endif

#endif
