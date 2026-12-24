/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVPlayerLayer.h>
#import <AVFoundation/AVPlayer.h>
#import <AVFoundation/AVPlayerVideoOutput.h>
#import <AVFoundation/GSAVSampleBuffer.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVPlayerLayer

+ (id) playerLayerWithPlayer: (AVPlayer *)player
{
  AVPlayerLayer *layer = AUTORELEASE([self new]);
  [layer setPlayer: player];
  return layer;
}

- (AVPlayer *) player
{
  return [_output player];
}

- (void) setPlayer: (AVPlayer *)player
{
  [_output detach];
  DESTROY(_output);
  if (player)
    _output = [[AVPlayerVideoOutput alloc] initWithPlayer: player];
}

- (GSAVSampleBuffer *) copyCurrentSampleBuffer
{
  return [_output copyCurrentSampleBuffer];
}

- (BOOL) isReadyForDisplay
{
  GSAVSampleBuffer *sample = [self copyCurrentSampleBuffer];
  BOOL ready = sample != nil;
  RELEASE(sample);
  return ready;
}

- (void) dealloc
{
  [_output detach];
  RELEASE(_output);
  DEALLOC
}

@end
#endif
