/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVAssetCache_h_GNUSTEP_INCLUDE
#define _AVAssetCache_h_GNUSTEP_INCLUDE

#import <Foundation/NSObject.h>
#import <Foundation/NSArray.h>

@class AVMediaSelectionGroup;
@class NSURL;

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVAssetCache : NSObject
{
@private
  NSURL *_URL;
  BOOL _playableOffline;
}

/** Whether the cached media can be played without a network connection. */
- (BOOL) isPlayableOffline;

/** Returns locally cached options, or an empty array if none are available. */
- (NSArray *) mediaSelectionOptionsInMediaSelectionGroup:
  (AVMediaSelectionGroup *)mediaSelectionGroup;

@end

#endif

#endif
