/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVFragmentedMovieMinder_h_GNUSTEP_INCLUDE
#define _AVFragmentedMovieMinder_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)
@class AVFragmentedMovie;

@interface AVFragmentedMovieMinder : NSObject
{
  NSTimer *_timer;
  NSMutableArray *_items;
  NSTimeInterval _mindingInterval;
}
@property (nonatomic, assign) NSTimeInterval mindingInterval;

- (id) init;

+ (id) fragmentedMovieMinderWithMovie: (AVFragmentedMovie *)movie
                     mindingInterval: (NSTimeInterval)interval;

- (id) initWithMovie: (AVFragmentedMovie *)movie
    mindingInterval: (NSTimeInterval)interval;

- (void) addMovie: (AVFragmentedMovie *)movie;

- (void) removeMovie: (AVFragmentedMovie *)movie;

- (NSArray *) movies;

- (void) refresh;
@end
#endif
#endif
