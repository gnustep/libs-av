/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import "GSAVRunLoopTimer.h"
#import <AVFoundation/AVFragmentedMovieMinder.h>
#import <AVFoundation/AVFragmentedMovie.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVFragmentedMovieMinder
@synthesize mindingInterval = _mindingInterval;

- (id) init
{
  if ((self = [super init]))
    {
      _items = [NSMutableArray new];
    }
  return self;
}

+ (id) fragmentedMovieMinderWithMovie: (AVFragmentedMovie *)movie
                     mindingInterval: (NSTimeInterval)interval
{
  return AUTORELEASE([[self alloc] initWithMovie: movie mindingInterval: interval]);
}

- (id) initWithMovie: (AVFragmentedMovie *)movie
    mindingInterval: (NSTimeInterval)interval
{
  if ((self = [self init]))
    {
      [self setMindingInterval: interval];
      [self addMovie: movie];
    }
  return self;
}

- (void) addMovie: (AVFragmentedMovie *)movie
{
  if (movie && ![_items containsObject: movie])
    [_items addObject: movie];
}

- (void) removeMovie: (AVFragmentedMovie *)movie
{
  [_items removeObjectIdenticalTo: movie];
}

- (NSArray *) movies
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
  for (AVFragmentedMovie *item in _items)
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
