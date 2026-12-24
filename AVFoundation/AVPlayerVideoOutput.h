/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVPlayerVideoOutput_h_GNUSTEP_INCLUDE
#define _AVPlayerVideoOutput_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)
@class AVPlayer;
@class AVPlayerItem;
@class AVPlayerItemVideoOutput;
@class GSAVSampleBuffer;

@interface AVPlayerVideoOutput : NSObject
{
  AVPlayerItem *_item;
  AVPlayerItemVideoOutput *_output;
  AVPlayer *_player;
}
@property (nonatomic, readonly) AVPlayer *player;

- (id) initWithPlayer: (AVPlayer *)player;

- (GSAVSampleBuffer *) copyCurrentSampleBuffer;

- (void) detach;
@end
#endif
#endif
