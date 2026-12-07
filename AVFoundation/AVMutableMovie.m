/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVMutableMovie.h>
#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVMutableMovie

- (AVMediaDataStorage *) defaultMediaDataStorage
{
  return _defaultMediaDataStorage;
}

- (void) setDefaultMediaDataStorage: (AVMediaDataStorage *)value
{
  ASSIGN(_defaultMediaDataStorage, value);
}

- (void) dealloc
{
  RELEASE(_defaultMediaDataStorage);
  DEALLOC
}

@end

#endif
