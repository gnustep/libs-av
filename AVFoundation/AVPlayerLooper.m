/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVPlayerLooper.h>
#import <AVFoundation/AVPlayerItem.h>
#import <AVFoundation/AVQueuePlayer.h>
#import <AVFoundation/AVMediaFormat.h>
#import <AVFoundation/AVPlayer.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVPlayerLooper
@synthesize player = _player;
@synthesize templateItem = _templateItem;
@synthesize loopCount = _loopCount;

+ (id) playerLooperWithPlayer: (AVQueuePlayer *)player
                templateItem: (AVPlayerItem *)item
{
  return AUTORELEASE([[self alloc] initWithPlayer: player templateItem: item]);
}

- (id) initWithPlayer: (AVQueuePlayer *)player templateItem: (AVPlayerItem *)item
{
  if ((self = [super init]))
    {
      if (!player || ![item asset])
        {
          RELEASE(self);
          return nil;
        }
      ASSIGN(_player, player);
      ASSIGN(_templateItem, item);
      _replicas = [NSMutableArray new];
      [self _enqueue];
      [self _enqueue];
      [[NSNotificationCenter defaultCenter]
        addObserver: self
           selector: @selector(_ended:)
               name: AVPlayerItemDidPlayToEndTimeNotification
             object: nil];
    }
  return self;
}

- (NSArray *) loopingPlayerItems
{
  return AUTORELEASE([_replicas copy]);
}

- (void) _enqueue
{
  AVPlayerItem *item = [AVPlayerItem playerItemWithAsset: [_templateItem asset]];
  [_replicas addObject: item];
  [_player insertItem: item afterItem: nil];
}

- (void) _ended: (NSNotification *)note
{
  if (![_replicas containsObject: [note object]])
    return;
  [_replicas removeObjectIdenticalTo: [note object]];
  _loopCount++;
  [self _enqueue];
}

- (void) disableLooping
{
  [[NSNotificationCenter defaultCenter] removeObserver: self];
  for (AVPlayerItem *item in _replicas)
    if (item != [_player currentItem])
      [_player removeItem: item];
  [_replicas removeAllObjects];
}

- (void) dealloc
{
  [self disableLooping];
  RELEASE(_replicas);
  RELEASE(_player);
  RELEASE(_templateItem);
  DEALLOC
}

@end
#endif
