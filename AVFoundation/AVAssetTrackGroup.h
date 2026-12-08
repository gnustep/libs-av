/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVAssetTrackGroup_h_GNUSTEP_INCLUDE
#define _AVAssetTrackGroup_h_GNUSTEP_INCLUDE

#import <Foundation/NSObject.h>
#import <Foundation/NSArray.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVAssetTrackGroup : NSObject <NSCopying>
{
  NSArray * _trackIDs;
}

/**
 * Initializes the group with a copy of <var>trackIDs</var>.
 */
- (id) initWithTrackIDs: (NSArray *)trackIDs;

/**
 * Returns the identifiers of tracks in the group.
 */
- (NSArray *) trackIDs;

@end

#endif

#endif
