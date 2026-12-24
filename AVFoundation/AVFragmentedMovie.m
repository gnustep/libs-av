/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVFragmentedMovie.h>
#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVFragmentedMovie

- (id) init
{
  return [super init];
}

- (BOOL) refreshFragments
{
  if (![_URL isFileURL]) return NO;
  AVURLAsset *fresh = AUTORELEASE([[AVURLAsset alloc] initWithURL: _URL
    options: nil]);
  if (![fresh isPlayable]) return NO;
  ASSIGNCOPY(_tracks, [fresh tracks]);
  ASSIGNCOPY(_metadata, [fresh commonMetadata]);
  _playable = YES;
  _duration = [fresh duration];
  ASSIGN(_sourceAsset, fresh);
  return YES;
}

@end

#endif
