/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import "GSAVAssetIOPrivate.h"

@implementation AVAssetReaderTrackOutput

+ (id) assetReaderTrackOutputWithTrack: (AVAssetTrack *)track
                      outputSettings: (NSDictionary *)settings
{
  return AUTORELEASE([[self alloc] initWithTrack: track outputSettings: settings]);
}

- (id) initWithTrack: (AVAssetTrack *)track
     outputSettings: (NSDictionary *)settings
{
  self = [super init];
  if (self != nil)
    {
      if (track == nil) { RELEASE(self); return nil; }
      ASSIGN(_track, track);
      ASSIGNCOPY(_outputSettings, settings);
    }
  return self;
}

- (void) dealloc
{
  RELEASE(_track);
  RELEASE(_outputSettings);
  DEALLOC
}

- (AVAssetTrack *) track
{
  return _track;
}

- (NSDictionary *) outputSettings
{
  return _outputSettings;
}

- (NSString *) mediaType
{
  return [_track mediaType];
}

@end
