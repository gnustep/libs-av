/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVCompositionTrack.h>
#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVCompositionTrack

- (id) initWithMediaType: (NSString *)mediaType
                 trackID: (int)trackID
         naturalTimeScale: (CMTimeScale)timeScale
{
  self = [super initWithMediaType: mediaType trackID: trackID
    naturalTimeScale: timeScale];
  if (self != nil) _segments = [[NSArray alloc] init];
  return self;
}

- (NSArray *) segments
{
  return _segments;
}

- (void) dealloc
{
  RELEASE(_segments);
  DEALLOC
}

@end

#endif
