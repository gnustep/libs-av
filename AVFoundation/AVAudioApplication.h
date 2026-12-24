/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVAudioApplication_h_GNUSTEP_INCLUDE
#define _AVAudioApplication_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVAudioApplication : NSObject
{
  BOOL _inputMuted;
}
@property (nonatomic, readonly) BOOL inputMuted;

+ (id) sharedInstance;

- (BOOL) setInputMuted: (BOOL)muted error: (NSError **)error;

- (BOOL) isInputMuted;
@end
#endif
#endif
