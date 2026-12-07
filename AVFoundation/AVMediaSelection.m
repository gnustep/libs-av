/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVMediaSelection.h>
#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVMediaSelection

- (id) initWithAsset: (AVAsset *)asset
{
  self = [super init];
  if (self != nil)
    {
      ASSIGN(_asset, asset);
    }
  return self;
}

- (AVAsset *) asset
{
  return _asset;
}

- (void) dealloc
{
  RELEASE(_asset);
  DEALLOC
}

- (AVMediaSelectionOption *) selectedMediaOptionInMediaSelectionGroup:
  (AVMediaSelectionGroup *)group
{
  AVMediaSelectionOption *option = [group defaultOption];

  if (option == nil && ![group allowsEmptySelection])
    {
      NSArray *options = [AVMediaSelectionGroup
        playableMediaSelectionOptionsFromArray: [group options]];
      option = [options count] == 0 ? nil : [options objectAtIndex: 0];
    }
  return option;
}

- (BOOL) mediaSelectionCriteriaCanBeAppliedAutomaticallyToMediaSelectionGroup:
  (AVMediaSelectionGroup *)group
{
  return group != nil;
}

- (id) copyWithZone: (NSZone *)zone
{
  return RETAIN(self);
}

@end

#endif
