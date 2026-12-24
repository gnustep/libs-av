/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVAssetReaderAudioMixOutput.h>
#import <AVFoundation/AVAssetTrack.h>
#import <AVFoundation/AVAudioMix.h>
#import <AVFoundation/AVMediaFormat.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVAssetReaderAudioMixOutput
@synthesize audioTracks = _audioTracks;
@synthesize audioMix = _audioMix;

+ (id) assetReaderAudioMixOutputWithAudioTracks: (NSArray *)tracks
                                 audioSettings: (NSDictionary *)settings
{
  return AUTORELEASE([[self alloc] initWithAudioTracks: tracks
                                         audioSettings: settings]);
}

- (id) initWithAudioTracks: (NSArray *)tracks audioSettings: (NSDictionary *)settings
{
  if (![tracks count])
    {
      RELEASE(self);
      return nil;
    }
  for (AVAssetTrack *track in tracks)
    if (![[track mediaType] isEqual: AVMediaTypeAudio])
      {
        RELEASE(self);
        return nil;
      }
  if ((self = [super initWithTrack: [tracks firstObject]
                    outputSettings: settings ?: [NSDictionary dictionary]]))
    ASSIGNCOPY(_audioTracks, tracks);
  return self;
}

- (NSDictionary *) audioSettings
{
  return [self outputSettings];
}

- (void) dealloc
{
  RELEASE(_audioTracks);
  RELEASE(_audioMix);
  DEALLOC
}

@end
#endif
