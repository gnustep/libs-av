/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVMutableVideoCompositionInstruction.h>
#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVMutableVideoCompositionInstruction

+ (id) videoCompositionInstruction
{
  return AUTORELEASE([[self alloc] init]);
}

- (void) setTimeRange: (CMTimeRange)value
{
  _timeRange = value;
}

- (void) setEnablePostProcessing: (BOOL)value
{
  _enablePostProcessing = value;
}

- (void) setLayerInstructions: (NSArray *)value
{
  ASSIGNCOPY(_layerInstructions, value);
}

@end

#endif
