/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVPlayerLayer_h_GNUSTEP_INCLUDE
#define _AVPlayerLayer_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)
@class AVPlayer;
@class AVPlayerVideoOutput;
@class GSAVSampleBuffer;

@interface AVPlayerLayer : NSObject
{
  AVPlayerVideoOutput *_output;
}

+ (id) playerLayerWithPlayer: (AVPlayer *)player;

- (AVPlayer *) player;

- (void) setPlayer: (AVPlayer *)player;

/** Returns a retained RGB24 frame. With Cairo, the layer composites active
 * subtitles from the item's attached legible outputs onto the frame.
 * Use AVPlayerVideoOutput for the original video pixels. */
- (GSAVSampleBuffer *) copyCurrentSampleBuffer;

- (BOOL) isReadyForDisplay;
@end
#endif
#endif
