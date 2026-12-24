/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import "GSAVRunLoopTimer.h"
#import <AVFoundation/AVFragmentedAssetMinder.h>
#import <AVFoundation/AVFragmentedAsset.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVFragmentedAssetMinder
@synthesize mindingInterval = _mindingInterval;

- (id) init
{
  if ((self = [super init]))
    {
      _items = [NSMutableArray new];
    }
  return self;
}

+ (id) fragmentedAssetMinderWithAsset: (AVFragmentedAsset *)asset
                     mindingInterval: (NSTimeInterval)interval
{
  return AUTORELEASE([[self alloc] initWithAsset: asset mindingInterval: interval]);
}

- (id) initWithAsset: (AVFragmentedAsset *)asset
    mindingInterval: (NSTimeInterval)interval
{
  if ((self = [self init]))
    {
      [self setMindingInterval: interval];
      [self addAsset: asset];
    }
  return self;
}

- (void) addAsset: (AVFragmentedAsset *)asset
{
  if (asset && ![_items containsObject: asset])
    [_items addObject: asset];
}

- (void) removeAsset: (AVFragmentedAsset *)asset
{
  [_items removeObjectIdenticalTo: asset];
}

- (NSArray *) assets
{
  return AUTORELEASE([_items copy]);
}

- (void) setMindingInterval: (NSTimeInterval)interval
{
  [_timer invalidate];
  DESTROY(_timer);
  _mindingInterval = interval;
  if (isfinite(interval) && interval > 0)
    _timer = RETAIN([GSAVRunLoopTimer schedule: interval
                                        target: self
                                      selector: @selector(_refresh:)]);
}

- (void) _refresh: (NSTimer *)timer
{
  [self refresh];
}

- (void) refresh
{
  for (AVFragmentedAsset *item in _items)
    [item refreshFragments];
}

- (void) dealloc
{
  [_timer invalidate];
  DESTROY(_timer);
  RELEASE(_items);
  DEALLOC
}

@end
#endif
