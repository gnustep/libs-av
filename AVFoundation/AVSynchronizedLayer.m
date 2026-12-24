/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVSynchronizedLayer.h>
#import <AVFoundation/AVPlayer.h>
#import <AVFoundation/AVPlayerItem.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVSynchronizedLayer
@synthesize playerItem = _playerItem;

+ (id) synchronizedLayerWithPlayerItem: (AVPlayerItem *)item
{
  if (!item)
    return nil;
  AVSynchronizedLayer *layer = AUTORELEASE([self new]);
  layer->_playerItem = RETAIN(item);
  return layer;
}

- (CMTime) timeForPlayer: (AVPlayer *)player
{
  return _playerItem && [player currentItem] == _playerItem ? [player currentTime]
                                                            : kCMTimeInvalid;
}

- (void) dealloc
{
  RELEASE(_playerItem);
  DEALLOC
}

@end
#endif
