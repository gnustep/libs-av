/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVMutableComposition.h>
#import <Foundation/Foundation.h>
#include <limits.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVMutableComposition

+ (id) composition
{
  return AUTORELEASE([[self alloc] init]);
}

- (AVMutableCompositionTrack *) addMutableTrackWithMediaType: (NSString *)type
                                         preferredTrackID: (int)trackID
{
  NSEnumerator *enumerator;
  AVAssetTrack *existing;
  AVMutableCompositionTrack *track;
  NSMutableArray *tracks;
  int selectedID;

  if (type == nil) return nil;
  selectedID = trackID;
  if (selectedID == 0)
    {
      selectedID = 1;
      for (;;)
        {
          BOOL used = NO;

          enumerator = [_tracks objectEnumerator];
          while ((existing = [enumerator nextObject]) != nil)
            {
              if ([existing trackID] == selectedID)
                {
                  used = YES;
                  break;
                }
            }
          if (!used) break;
          if (selectedID == INT_MAX) return nil;
          ++selectedID;
        }
    }
  enumerator = [_tracks objectEnumerator];
  while ((existing = [enumerator nextObject]) != nil)
    if ([existing trackID] == selectedID) return nil;
  track = AUTORELEASE([[AVMutableCompositionTrack alloc]
    initWithMediaType: type trackID: selectedID naturalTimeScale: 600]);
  tracks = [NSMutableArray arrayWithArray: _tracks];
  [tracks addObject: track];
  ASSIGNCOPY(_tracks, tracks);
  return track;
}

- (void) removeTrack: (AVCompositionTrack *)track
{
  NSMutableArray *tracks;

  tracks = [NSMutableArray arrayWithArray: _tracks];
  [tracks removeObjectIdenticalTo: track];
  ASSIGNCOPY(_tracks, tracks);
}

@end

#endif
