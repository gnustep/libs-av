/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVAssetWriterInputPassDescription.h>
#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVAssetWriterInputPassDescription

- (id) init
{
  self = [super init];
  if (self != nil)
    {
      _sourceTimeRanges = [[NSArray alloc] init];
    }
  return self;
}

- (NSArray *) sourceTimeRanges
{
  return _sourceTimeRanges;
}

- (void) dealloc
{
  RELEASE(_sourceTimeRanges);
  DEALLOC
}

@end

#endif
