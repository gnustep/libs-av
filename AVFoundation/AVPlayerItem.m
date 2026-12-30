/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import "AVPlayerItem.h"
#import "AVPlayerItemVideoOutput.h"
#import "AVPlayerItemLegibleOutput.h"
#import "AVPlayerItemMetadataOutput.h"
#import "AVMediaFormat.h"

@interface AVPlayerItemLegibleOutput (Attachment)
- (void) _attachToAsset: (AVAsset *)asset;
@end

@implementation AVPlayerItem

+ (id) playerItemWithAsset: (AVAsset *)asset
{
  return AUTORELEASE([[self alloc] initWithAsset: asset]);
}

+ (id) playerItemWithURL: (NSURL *)URL
{
  return [self playerItemWithAsset: [AVAsset assetWithURL: URL]];
}

- (id) initWithAsset: (AVAsset *)asset
{
  self = [super init];
  if (self != nil)
    {
      ASSIGN(_asset, asset);
      _outputs = [NSMutableArray new];
      _status = [_asset isPlayable] ? AVPlayerItemStatusReadyToPlay
        : AVPlayerItemStatusFailed;
    }
  return self;
}

- (void) dealloc
{
  RELEASE(_outputs);
  RELEASE(_asset);
  RELEASE(_error);
  [super dealloc];
}

- (AVAsset *) asset
{
  return _asset;
}

- (AVPlayerItemStatus) status
{
  return _status;
}

- (NSError *) error
{
  return _error;
}

- (CMTime) duration
{
  return [_asset duration];
}

- (NSArray *) subtitleStringsAtTime: (CMTime)time
{
  NSMutableArray *strings = [NSMutableArray array];
  for (AVPlayerItemOutput *output in _outputs)
    if ([output isKindOfClass: [AVPlayerItemLegibleOutput class]]
        && ![output suppressesPlayerRendering])
      [strings addObjectsFromArray:
        [(AVPlayerItemLegibleOutput *)output stringsAtTime: time]];
  return strings;
}

- (NSArray *) outputs
{
  return AUTORELEASE([_outputs copy]);
}

- (void) addOutput: (AVPlayerItemOutput *)output
{
  if (!output || [_outputs containsObject: output]) return;
  if ([output isKindOfClass: [AVPlayerItemLegibleOutput class]])
    [(AVPlayerItemLegibleOutput *)output _attachToAsset: _asset];
  if ([output isKindOfClass: [AVPlayerItemMetadataOutput class]])
    [(AVPlayerItemMetadataOutput *)output loadMetadataFromAsset: _asset];
  [_outputs addObject: output];
}

- (void) removeOutput: (AVPlayerItemOutput *)output
{
  [_outputs removeObjectIdenticalTo: output];
}
@end
