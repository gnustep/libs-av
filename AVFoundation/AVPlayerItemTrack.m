/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVPlayerItemTrack.h>
#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVPlayerItemTrack

- (id) init
{
  self = [super init];
  if (self != nil)
    {
      _enabled = YES;
    }
  return self;
}

- (id) initWithAssetTrack: (AVAssetTrack *)track
{
  self = [self init];
  if (self != nil)
    {
      ASSIGN(_assetTrack, track);
    }
  return self;
}

- (AVAssetTrack *) assetTrack
{
  return _assetTrack;
}

- (BOOL) isEnabled
{
  return _enabled;
}

- (void) setEnabled: (BOOL)value
{
  _enabled = value;
}

- (NSString *) videoFieldMode
{
  return _videoFieldMode;
}

- (void) setVideoFieldMode: (NSString *)value
{
  ASSIGNCOPY(_videoFieldMode, value);
}

- (float) currentVideoFrameRate
{
  return 0.0f;
}

- (void) dealloc
{
  RELEASE(_assetTrack);
  RELEASE(_videoFieldMode);
  DEALLOC
}

@end

#endif
