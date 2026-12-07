/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVAssetTrackGroup.h>
#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVAssetTrackGroup

- (id) init
{
  self = [super init];
  if (self != nil)
    {
      _trackIDs = [[NSArray alloc] init];
    }
  return self;
}

- (id) initWithTrackIDs: (NSArray *)trackIDs
{
  self = [self init];
  if (self != nil)
    {
      ASSIGNCOPY(_trackIDs, trackIDs);
    }
  return self;
}

- (NSArray *) trackIDs
{
  return _trackIDs;
}

- (id) copyWithZone: (NSZone *)zone
{
  return RETAIN(self);
}

- (void) dealloc
{
  RELEASE(_trackIDs);
  DEALLOC
}

@end

#endif
