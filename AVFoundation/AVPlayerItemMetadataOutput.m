/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import "AVAssetReader.h"
#import "AVAssetReaderTrackOutput.h"
#import "AVMediaFormat.h"
#import "AVMutableMetadataItem.h"
#import "AVAssetReaderOutputMetadataAdaptor.h"
#import <AVFoundation/AVPlayerItemMetadataOutput.h>
#import <AVFoundation/AVMetadataItem.h>
#import <AVFoundation/AVTimedMetadataGroup.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVPlayerItemMetadataOutput
@synthesize identifiers = _identifiers;
@synthesize timedMetadataGroups = _timedMetadataGroups;

- (id) initWithIdentifiers: (NSArray *)identifiers
{
  if ((self = [super init]))
    ASSIGNCOPY(_identifiers, identifiers);
  return self;
}

- (NSArray *) metadataAtTime: (CMTime)time
{
  NSMutableArray *items = [NSMutableArray array];
  for (AVTimedMetadataGroup *group in _timedMetadataGroups)
    {
      CMTimeRange range = [group timeRange];
      double t = CMTimeGetSeconds(time) - CMTimeGetSeconds(range.start);
      if (t < 0 || (t != 0 && t >= CMTimeGetSeconds(range.duration)))
        continue;
      for (AVMetadataItem *item in [group items])
        if (![_identifiers count] || [_identifiers containsObject: [item key]])
          [items addObject: item];
    }
  return items;
}

- (BOOL) loadMetadataFromAsset: (AVAsset *)asset
{
  AVAssetTrack *track =
    [[asset tracksWithMediaType: AVMediaTypeMetadata] firstObject];
  if (!track)
    return NO;
  AVAssetReader *reader = [AVAssetReader assetReaderWithAsset: asset error: NULL];
  if (!reader)
    return NO;
  AVAssetReaderTrackOutput *output =
    [AVAssetReaderTrackOutput assetReaderTrackOutputWithTrack: track
                                               outputSettings: nil];
  [reader addOutput: output];
  if (![reader startReading])
    return NO;
  NSMutableArray *groups = [NSMutableArray array];
  AVAssetReaderOutputMetadataAdaptor *adaptor =
    [AVAssetReaderOutputMetadataAdaptor
      assetReaderOutputMetadataAdaptorWithAssetReaderOutput: output];
  AVTimedMetadataGroup *group;
  while ((group = [adaptor nextTimedMetadataGroup]))
    [groups addObject: group];
  if ([reader status] != AVAssetReaderStatusCompleted)
    return NO;
  ASSIGNCOPY(_timedMetadataGroups, groups);
  return YES;
}

- (void) dealloc
{
  RELEASE(_identifiers);
  RELEASE(_timedMetadataGroups);
  DEALLOC
}

@end
#endif
