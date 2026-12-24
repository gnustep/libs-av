/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVAssetPlaybackAssistant.h>
#import <AVFoundation/AVAsset.h>
#import <AVFoundation/AVAssetTrack.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVAssetPlaybackAssistant
@synthesize asset = _asset;

+ (id) assetPlaybackAssistantWithAsset: (AVAsset *)asset
{
  if (!asset)
    return nil;
  AVAssetPlaybackAssistant *a = AUTORELEASE([self new]);
  a->_asset = RETAIN(asset);
  return a;
}

- (BOOL) isPlayable
{
  return [_asset isPlayable];
}

- (NSArray *) playbackConfigurationOptions
{
  NSMutableArray *options = [NSMutableArray array];
  for (AVAssetTrack *track in [_asset tracks])
    if (![options containsObject: [track mediaType]])
      [options addObject: [track mediaType]];
  return options;
}

- (void) dealloc
{
  RELEASE(_asset);
  DEALLOC
}

@end
#endif
