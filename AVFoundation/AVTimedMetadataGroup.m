/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVTimedMetadataGroup.h>
#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVTimedMetadataGroup

- (id) init
{
  self = [super init];
  if (self != nil)
    {
      _items = [[NSArray alloc] init];
      _timeRange = kCMTimeRangeInvalid;
    }
  return self;
}

- (id) initWithItems: (NSArray *)items timeRange: (CMTimeRange)timeRange
{
  self = [self init];
  if (self != nil)
    {
      ASSIGNCOPY(_items, items);
      _timeRange = timeRange;
    }
  return self;
}

- (NSArray *) items
{
  return _items;
}

- (CMTimeRange) timeRange
{
  return _timeRange;
}

- (id) copyWithZone: (NSZone *)zone
{
  return [[AVTimedMetadataGroup allocWithZone: zone]
    initWithItems: _items timeRange: _timeRange];
}

- (id) mutableCopyWithZone: (NSZone *)zone
{
  return [[NSClassFromString(@"AVMutableTimedMetadataGroup")
    allocWithZone: zone] initWithItems: _items timeRange: _timeRange];
}

- (void) dealloc
{
  RELEASE(_items);
  DEALLOC
}

@end

#endif
