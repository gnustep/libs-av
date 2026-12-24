/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVFragmentedAssetMinder_h_GNUSTEP_INCLUDE
#define _AVFragmentedAssetMinder_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)
@class AVFragmentedAsset;

@interface AVFragmentedAssetMinder : NSObject
{
  NSTimer *_timer;
  NSMutableArray *_items;
  NSTimeInterval _mindingInterval;
}
@property (nonatomic, assign) NSTimeInterval mindingInterval;

- (id) init;

+ (id) fragmentedAssetMinderWithAsset: (AVFragmentedAsset *)asset
                     mindingInterval: (NSTimeInterval)interval;

- (id) initWithAsset: (AVFragmentedAsset *)asset
    mindingInterval: (NSTimeInterval)interval;

- (void) addAsset: (AVFragmentedAsset *)asset;

- (void) removeAsset: (AVFragmentedAsset *)asset;

- (NSArray *) assets;

- (void) refresh;
@end
#endif
#endif
