/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVAudioMix_h_GNUSTEP_INCLUDE
#define _AVAudioMix_h_GNUSTEP_INCLUDE

#import <Foundation/NSObject.h>
#import <Foundation/NSArray.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVAudioMix : NSObject <NSCopying, NSMutableCopying>
{
  NSArray * _inputParameters;
}

/**
 * Returns the audio mixing parameters for the input tracks.
 */
- (NSArray *) inputParameters;

@end

#endif

#endif
