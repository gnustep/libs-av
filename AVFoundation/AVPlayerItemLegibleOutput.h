/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVPlayerItemLegibleOutput_h_GNUSTEP_INCLUDE
#define _AVPlayerItemLegibleOutput_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>
#import <AVFoundation/AVPlayerItemOutput.h>
#import <AVFoundation/AVTime.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@class AVAsset, AVAssetTrack;
@interface AVPlayerItemLegibleOutput : AVPlayerItemOutput
{
  NSArray *_cues;
  BOOL _automaticCues;
}
@property (nonatomic, copy) NSArray *cues;

/** Active text in cue order, including starts and excluding ends. */
- (NSArray *) stringsAtTime: (CMTime)time;

/** Load the first supported text track, including local SRT and WebVTT
 * files. Explicitly loaded or supplied cues survive attachment to an item.
 * A failed load leaves the existing cues intact. */
- (BOOL) loadCuesFromAsset: (AVAsset *)asset;

/** GNUstep extension. Load a specific AVMediaTypeText track from asset. */
- (BOOL) loadCuesFromAsset: (AVAsset *)asset track: (AVAssetTrack *)track;
@end
#endif
#endif
