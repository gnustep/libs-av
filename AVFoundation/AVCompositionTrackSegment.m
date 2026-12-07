/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVCompositionTrackSegment.h>
#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVCompositionTrackSegment

+ (id) compositionTrackSegmentWithURL: (NSURL *)URL
                              trackID: (CMPersistentTrackID)trackID
                      sourceTimeRange: (CMTimeRange)sourceTimeRange
                      targetTimeRange: (CMTimeRange)targetTimeRange
{
  return AUTORELEASE([[self alloc] initWithURL: URL trackID: trackID
    sourceTimeRange: sourceTimeRange targetTimeRange: targetTimeRange]);
}

+ (id) compositionTrackSegmentWithTimeRange: (CMTimeRange)timeRange
{
  return AUTORELEASE([[self alloc] initWithTimeRange: timeRange]);
}

- (id) initWithURL: (NSURL *)URL trackID: (CMPersistentTrackID)trackID
  sourceTimeRange: (CMTimeRange)sourceTimeRange
  targetTimeRange: (CMTimeRange)targetTimeRange
{
  self = [super init];
  if (self != nil)
    {
      ASSIGNCOPY(_sourceURL, URL);
      _sourceTrackID = trackID;
      _timeMapping = CMTimeMappingMake(sourceTimeRange, targetTimeRange);
    }
  return self;
}

- (id) initWithTimeRange: (CMTimeRange)timeRange
{
  return [self initWithURL: nil trackID: kCMPersistentTrackID_Invalid
    sourceTimeRange: kCMTimeRangeInvalid targetTimeRange: timeRange];
}

- (BOOL) isEmpty
{
  return _sourceURL == nil;
}

- (NSURL *) sourceURL
{
  return _sourceURL;
}

- (CMPersistentTrackID) sourceTrackID
{
  return _sourceTrackID;
}

- (void) dealloc
{
  RELEASE(_sourceURL);
  DEALLOC
}

@end

#endif
