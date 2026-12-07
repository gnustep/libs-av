/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVMovie.h>
#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVMovie

+ (id) movieWithURL: (NSURL *)URL options: (NSDictionary *)options
{
  return AUTORELEASE([[self alloc] initWithURL: URL options: options]);
}

- (id) initWithURL: (NSURL *)URL options: (NSDictionary *)options
{
  self = [super init];
  if (self != nil)
    {
      _sourceAsset = [[AVURLAsset alloc] initWithURL: URL options: options];
      ASSIGN(_URL, URL);
      ASSIGNCOPY(_tracks, [_sourceAsset tracks]);
      ASSIGNCOPY(_metadata, [_sourceAsset commonMetadata]);
      _duration = [_sourceAsset duration];
      _playable = [_sourceAsset isPlayable];
    }
  return self;
}

- (NSURL *) URL
{
  return _URL;
}

- (void) dealloc
{
  RELEASE(_sourceAsset);
  DEALLOC
}

@end

#endif
