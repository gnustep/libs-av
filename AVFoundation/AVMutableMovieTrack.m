/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVMutableMovieTrack.h>
#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVMutableMovieTrack

- (AVMediaDataStorage *) mediaDataStorage
{
  return _mediaDataStorage;
}

- (void) setMediaDataStorage: (AVMediaDataStorage *)value
{
  ASSIGN(_mediaDataStorage, value);
}

- (void) dealloc
{
  RELEASE(_mediaDataStorage);
  DEALLOC
}

@end

#endif
