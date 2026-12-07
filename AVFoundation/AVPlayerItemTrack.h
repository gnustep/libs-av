/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVPlayerItemTrack_h_GNUSTEP_INCLUDE
#define _AVPlayerItemTrack_h_GNUSTEP_INCLUDE

#import <Foundation/NSObject.h>
#import <AVFoundation/AVAssetTrack.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVPlayerItemTrack : NSObject
{
  AVAssetTrack * _assetTrack;
  BOOL _enabled;
  NSString * _videoFieldMode;
}

- (id) initWithAssetTrack: (AVAssetTrack *)track;
- (AVAssetTrack *) assetTrack;
- (BOOL) isEnabled;
- (void) setEnabled: (BOOL)enabled;
- (NSString *) videoFieldMode;
- (void) setVideoFieldMode: (NSString *)mode;
- (float) currentVideoFrameRate;
@end

#endif

#endif
