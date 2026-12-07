/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVAssetDownloadContentConfiguration.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVAssetDownloadContentConfiguration

- (id) init
{
  self = [super init];
  if (self != nil)
    {
      _variantQualifiers = [[NSArray alloc] init];
      _mediaSelections = [[NSArray alloc] init];
    }
  return self;
}

- (void) dealloc
{
  RELEASE(_variantQualifiers);
  RELEASE(_mediaSelections);
  DEALLOC
}

- (id) copyWithZone: (NSZone *)zone
{
  AVAssetDownloadContentConfiguration *configuration;

  configuration = [[[self class] allocWithZone: zone] init];
  [configuration setVariantQualifiers: _variantQualifiers];
  [configuration setMediaSelections: _mediaSelections];
  return configuration;
}

- (NSArray *) variantQualifiers
{
  return _variantQualifiers;
}

- (void) setVariantQualifiers: (NSArray *)qualifiers
{
  ASSIGNCOPY(_variantQualifiers, qualifiers);
}

- (NSArray *) mediaSelections
{
  return _mediaSelections;
}

- (void) setMediaSelections: (NSArray *)selections
{
  ASSIGNCOPY(_mediaSelections, selections);
}

@end

#endif
