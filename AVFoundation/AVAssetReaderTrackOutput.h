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

/**
 * Returns an autoreleased output for <var>track</var>. Nil
 * <var>settings</var> requests compressed packets; a settings dictionary
 * requests decoded samples.
 */
+ (id) assetReaderTrackOutputWithTrack: (AVAssetTrack *)track
                      outputSettings: (NSDictionary *)settings;

/**
 * Initializes an output for <var>track</var>, copying <var>settings</var>.
 * Nil settings request compressed packets; a dictionary requests decoded
 * samples. Returns nil for a nil track.
 */
- (id) initWithTrack: (AVAssetTrack *)track
     outputSettings: (NSDictionary *)settings;

/**
 * Returns the asset track read by this output.
 */
- (AVAssetTrack *) track;

/**
 * Returns the output format settings; nil requests compressed sample
 * passthrough for asset I/O.
 */
- (NSDictionary *) outputSettings;

@end

#endif
