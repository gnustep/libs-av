/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVTimedMetadataGroup_h_GNUSTEP_INCLUDE
#define _AVTimedMetadataGroup_h_GNUSTEP_INCLUDE

#import <Foundation/NSObject.h>
#import <Foundation/NSArray.h>
#import <AVFoundation/AVTime.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVTimedMetadataGroup : NSObject <NSCopying, NSMutableCopying>
{
  NSArray * _items;
  CMTimeRange _timeRange;
}

- (id) initWithItems: (NSArray *)items timeRange: (CMTimeRange)timeRange;
- (NSArray *) items;
- (CMTimeRange) timeRange;
@end

#endif

#endif
