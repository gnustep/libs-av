/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVAssetTrackSegment.h>
#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVAssetTrackSegment

- (id) init
{
  self = [super init];
  if (self != nil)
    {
      _timeMapping = CMTimeMappingMake(kCMTimeRangeInvalid,
        kCMTimeRangeInvalid);
    }
  return self;
}

- (CMTimeMapping) timeMapping
{
  return _timeMapping;
}

- (BOOL) isEmpty
{
  return !AVTimeIsNumeric(_timeMapping.source.duration);
}

@end

#endif
