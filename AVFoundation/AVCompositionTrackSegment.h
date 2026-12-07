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

+ (id) compositionTrackSegmentWithURL: (NSURL *)URL
                              trackID: (CMPersistentTrackID)trackID
                      sourceTimeRange: (CMTimeRange)sourceTimeRange
                      targetTimeRange: (CMTimeRange)targetTimeRange;
+ (id) compositionTrackSegmentWithTimeRange: (CMTimeRange)timeRange;
- (id) initWithURL: (NSURL *)URL trackID: (CMPersistentTrackID)trackID
  sourceTimeRange: (CMTimeRange)sourceTimeRange
  targetTimeRange: (CMTimeRange)targetTimeRange;
- (id) initWithTimeRange: (CMTimeRange)timeRange;
- (NSURL *) sourceURL;
- (CMPersistentTrackID) sourceTrackID;
@end

#endif

#endif
