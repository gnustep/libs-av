/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVVideoComposition.h>
#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVVideoComposition

- (id) init
{
  self = [super init];
  if (self != nil)
    {
      _instructions = [[NSArray alloc] init];
      _frameDuration = CMTimeMake(1, 30);
      _renderSize = NSZeroSize;
      _renderScale = 1.0f;
    }
  return self;
}

- (NSArray *) instructions
{
  return _instructions;
}

- (CMTime) frameDuration
{
  return _frameDuration;
}

- (NSSize) renderSize
{
  return _renderSize;
}

- (float) renderScale
{
  return _renderScale;
}

- (void) dealloc
{
  RELEASE(_instructions);
  DEALLOC
}

@end

#endif
