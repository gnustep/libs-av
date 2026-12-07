/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVAssetReaderTrackOutput_h_GNUSTEP_INCLUDE
#define _AVAssetReaderTrackOutput_h_GNUSTEP_INCLUDE

#import <AVFoundation/AVAssetReaderOutput.h>
#import <AVFoundation/AVAssetTrack.h>

@interface AVAssetReaderTrackOutput : AVAssetReaderOutput
{
  AVAssetTrack *_track;
  NSDictionary *_outputSettings;
}

+ (id) assetReaderTrackOutputWithTrack: (AVAssetTrack *)track
                      outputSettings: (NSDictionary *)settings;
- (id) initWithTrack: (AVAssetTrack *)track
     outputSettings: (NSDictionary *)settings;
- (AVAssetTrack *) track;
- (NSDictionary *) outputSettings;

@end

#endif
