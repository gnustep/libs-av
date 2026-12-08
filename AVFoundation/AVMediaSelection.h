/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVMediaSelection_h_GNUSTEP_INCLUDE
#define _AVMediaSelection_h_GNUSTEP_INCLUDE

#import <Foundation/NSObject.h>
#import <AVFoundation/AVAsset.h>
#import <AVFoundation/AVMediaSelectionGroup.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVMediaSelection : NSObject <NSCopying>
{
  AVAsset * _asset;
}

/**
 * Initializes the receiver with <var>asset</var>.
 */
- (id) initWithAsset: (AVAsset *)asset;

/**
 * Returns the asset associated with the receiver.
 */
- (AVAsset *) asset;

/**
 * Returns the group's default option. If none exists and empty selection is
 * disallowed, returns the first playable option; otherwise returns nil.
 */
- (AVMediaSelectionOption *) selectedMediaOptionInMediaSelectionGroup:
  (AVMediaSelectionGroup *)group;

/**
 * Returns YES when <var>group</var> is non-nil.
 */
- (BOOL) mediaSelectionCriteriaCanBeAppliedAutomaticallyToMediaSelectionGroup:
  (AVMediaSelectionGroup *)group;

@end

#endif

#endif
