/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVMutableComposition_h_GNUSTEP_INCLUDE
#define _AVMutableComposition_h_GNUSTEP_INCLUDE

#import <AVFoundation/AVComposition.h>
#import <AVFoundation/AVMutableCompositionTrack.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVMutableComposition : AVComposition

/**
 * Returns an autoreleased mutable composition.
 */
+ (id) composition;

/**
 * Adds and returns a track of <var>type</var>. A zero <var>trackID</var>
 * selects an unused identifier. Returns nil for a nil type, a duplicate
 * identifier, or exhausted identifiers.
 */
- (AVMutableCompositionTrack *) addMutableTrackWithMediaType: (NSString *)type
                                         preferredTrackID: (int)trackID;

/**
 * Removes <var>track</var> from the composition by identity.
 */
- (void) removeTrack: (AVCompositionTrack *)track;

@end

#endif

#endif
