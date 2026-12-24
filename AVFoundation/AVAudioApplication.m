/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVAudioApplication.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVAudioApplication
@synthesize inputMuted = _inputMuted;

+ (id) sharedInstance
{
  static id instance = nil;
  @synchronized(self)
  {
    if (!instance)
      instance = [self new];
  }
  return instance;
}

- (BOOL) setInputMuted: (BOOL)muted error: (NSError **)error
{
  if (error)
    *error = nil;
  _inputMuted = muted;
  return YES;
}

- (BOOL) isInputMuted
{
  return _inputMuted;
}

@end
#endif
