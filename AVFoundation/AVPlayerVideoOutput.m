/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVPlayerVideoOutput.h>
#import <AVFoundation/AVPlayer.h>
#import <AVFoundation/AVPlayerItem.h>
#import <AVFoundation/AVPlayerItemVideoOutput.h>
#import <AVFoundation/GSAVSampleBuffer.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVPlayerVideoOutput
@synthesize player = _player;

- (id) initWithPlayer: (AVPlayer *)player
{
  if ((self = [super init]))
    {
      ASSIGN(_player, player);
      [self _attach];
    }
  return self;
}

- (void) _attach
{
  if (_item == [_player currentItem])
    return;
  [_item removeOutput: _output];
  ASSIGN(_item, [_player currentItem]);
  DESTROY(_output);
  _output = [AVPlayerItemVideoOutput new];
  [_item addOutput: _output];
}

- (GSAVSampleBuffer *) copyCurrentSampleBuffer
{
  [self _attach];
  return [_output copySampleBufferForItemTime: [_player currentTime]
                           itemTimeForDisplay: NULL];
}

- (void) detach
{
  [_item removeOutput: _output];
  DESTROY(_item);
  DESTROY(_output);
  DESTROY(_player);
}

- (void) dealloc
{
  [self detach];
  DEALLOC
}

@end
#endif
