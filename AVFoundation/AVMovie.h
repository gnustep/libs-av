/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVMovie_h_GNUSTEP_INCLUDE
#define _AVMovie_h_GNUSTEP_INCLUDE

#import <AVFoundation/AVAsset.h>
#import <AVFoundation/AVURLAsset.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVMovie : AVAsset
{
  AVURLAsset * _sourceAsset;
}

+ (id) movieWithURL: (NSURL *)URL options: (NSDictionary *)options;
- (id) initWithURL: (NSURL *)URL options: (NSDictionary *)options;
- (NSURL *) URL;
@end

#endif

#endif
