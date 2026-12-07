/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVVideoCompositionInstruction.h>
#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVVideoCompositionInstruction

- (id) init
{
  self = [super init];
  if (self != nil)
    {
      _timeRange = kCMTimeRangeInvalid;
      _enablePostProcessing = YES;
      _layerInstructions = [[NSArray alloc] init];
    }
  return self;
}

- (CMTimeRange) timeRange
{
  return _timeRange;
}

- (BOOL) enablePostProcessing
{
  return _enablePostProcessing;
}

- (NSArray *) layerInstructions
{
  return _layerInstructions;
}

- (void) dealloc
{
  RELEASE(_layerInstructions);
  DEALLOC
}

@end

#endif
