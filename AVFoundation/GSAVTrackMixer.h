/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import "GSAVMediaBackendPrivate.h"
@class AVAssetReaderTrackOutput, AVAudioMix, AVVideoComposition;
/* One pending buffer per track. Audio frames can span unrelated packet
   boundaries, so consume only the interval up to the next boundary. */
@interface GSAVTrackMixer : GSAVDecoder
{
  NSArray *_tracks;
  NSMutableArray *_decoders, *_samples;
  AVAudioMix *_mix;
  AVVideoComposition *_composition;
  BOOL _audio;
  double _cursor;
}

- (id) initWithOutput: (AVAssetReaderTrackOutput *)output
              tracks: (NSArray *)tracks
                 URL: (NSURL *)url
               range: (CMTimeRange)range
               error: (NSError **)error;
@end
