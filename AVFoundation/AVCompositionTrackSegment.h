/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVCompositionTrackSegment_h_GNUSTEP_INCLUDE
#define _AVCompositionTrackSegment_h_GNUSTEP_INCLUDE

#import <AVFoundation/AVAssetTrackSegment.h>
#import <Foundation/NSURL.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVCompositionTrackSegment : AVAssetTrackSegment
{
  NSURL * _sourceURL;
  CMPersistentTrackID _sourceTrackID;
}

/**
 * Returns an autoreleased segment mapping <var>sourceTimeRange</var> of
 * <var>trackID</var> at <var>URL</var> to <var>targetTimeRange</var>.
 */
+ (id) compositionTrackSegmentWithURL: (NSURL *)URL
                              trackID: (CMPersistentTrackID)trackID
                      sourceTimeRange: (CMTimeRange)sourceTimeRange
                      targetTimeRange: (CMTimeRange)targetTimeRange;

/**
 * Returns an autoreleased empty segment occupying <var>timeRange</var>.
 */
+ (id) compositionTrackSegmentWithTimeRange: (CMTimeRange)timeRange;

/**
 * Initializes a segment mapping the source track and time range to
 * <var>targetTimeRange</var>, copying <var>URL</var>.
 */
- (id) initWithURL: (NSURL *)URL trackID: (CMPersistentTrackID)trackID
  sourceTimeRange: (CMTimeRange)sourceTimeRange
  targetTimeRange: (CMTimeRange)targetTimeRange;

/**
 * Initializes an empty segment occupying <var>timeRange</var> with no
 * source URL or track.
 */
- (id) initWithTimeRange: (CMTimeRange)timeRange;

/**
 * Returns the source media URL, or nil for an empty segment.
 */
- (NSURL *) sourceURL;

/**
 * Returns the source track identifier, or kCMPersistentTrackID_Invalid for
 * an empty segment.
 */
- (CMPersistentTrackID) sourceTrackID;

@end

#endif

#endif
