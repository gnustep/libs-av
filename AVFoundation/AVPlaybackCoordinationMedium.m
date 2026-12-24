/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVPlaybackCoordinationMedium.h>
#import <AVFoundation/AVPlayer.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVPlaybackCoordinationMedium

- (id) init
{
  if ((self = [super init]))
    {
      _players = [NSMutableArray new];
    }
  return self;
}

- (void) addPlayer: (AVPlayer *)player
{
  if (player && ![_players containsObject: player])
    [_players addObject: player];
}

- (void) removePlayer: (AVPlayer *)player
{
  if (player)
    [_players removeObjectIdenticalTo: player];
}

- (NSArray *) players
{
  return AUTORELEASE([_players copy]);
}

- (void) coordinateRate: (float)rate time: (CMTime)time
{
  for (AVPlayer *player in [self players])
    {
      if (AVTimeIsNumeric(time))
        [player seekToTime: time];
      [player setRate: rate];
    }
}

- (void) dealloc
{
  RELEASE(_players);
  DEALLOC
}

@end
#endif
