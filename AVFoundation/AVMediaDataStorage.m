/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVMediaDataStorage.h>
#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVMediaDataStorage

- (NSURL *) URL
{
  return _URL;
}

- (void) dealloc
{
  RELEASE(_URL);
  DEALLOC
}

- (id) initWithURL: (NSURL *)URL options: (NSDictionary *)options
{
  self = [super init];
  if (self != nil)
    {
      ASSIGNCOPY(_URL, URL);
    }
  return self;
}

@end

#endif
