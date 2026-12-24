/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVPlayerItemMetadataCollector.h>
#import <AVFoundation/AVMetadataItem.h>
#import <AVFoundation/AVPlayerItem.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVPlayerItemMetadataCollector
@synthesize identifiers = _identifiers;
@synthesize classifyingLabels = _classifyingLabels;

- (id) initWithIdentifiers: (NSArray *)identifiers
        classifyingLabels: (NSArray *)labels
{
  if ((self = [super init]))
    {
      ASSIGNCOPY(_identifiers, identifiers);
      ASSIGNCOPY(_classifyingLabels, labels);
    }
  return self;
}

- (NSArray *) collectMetadataForItem: (AVPlayerItem *)item
{
  NSMutableArray *result = [NSMutableArray array];
  for (AVMetadataItem *entry in [[item asset] commonMetadata])
    if (![_identifiers count] || [_identifiers containsObject: [entry key]])
      [result addObject: entry];
  return result;
}

- (void) dealloc
{
  RELEASE(_identifiers);
  RELEASE(_classifyingLabels);
  DEALLOC
}

@end
#endif
