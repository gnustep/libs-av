/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVAssetReaderVideoCompositionOutput.h>
#import <AVFoundation/AVAssetTrack.h>
#import <AVFoundation/AVVideoComposition.h>
#import <AVFoundation/AVMediaFormat.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVAssetReaderVideoCompositionOutput
@synthesize videoTracks = _videoTracks;
@synthesize videoComposition = _videoComposition;

+ (id) assetReaderVideoCompositionOutputWithVideoTracks: (NSArray *)tracks
                                         videoSettings: (NSDictionary *)settings
{
  return AUTORELEASE([[self alloc] initWithVideoTracks: tracks
                                         videoSettings: settings]);
}

- (id) initWithVideoTracks: (NSArray *)tracks videoSettings: (NSDictionary *)settings
{
  if (![tracks count])
    {
      RELEASE(self);
      return nil;
    }
  for (AVAssetTrack *track in tracks)
    if (![[track mediaType] isEqual: AVMediaTypeVideo])
      {
        RELEASE(self);
        return nil;
      }
  if ((self = [super initWithTrack: [tracks firstObject]
                    outputSettings: settings ?: [NSDictionary dictionary]]))
    ASSIGNCOPY(_videoTracks, tracks);
  return self;
}

- (NSDictionary *) videoSettings
{
  return [self outputSettings];
}

- (void) dealloc
{
  RELEASE(_videoTracks);
  RELEASE(_videoComposition);
  DEALLOC
}

@end
#endif
