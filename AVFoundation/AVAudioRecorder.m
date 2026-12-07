/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVAudioRecorder.h>
#import <Foundation/Foundation.h>
#import "AVBackendPrivate.h"

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVAudioRecorder

- (id) init
{
  RELEASE(self);
  AVRaiseUnsupportedBackend(@"AVAudioRecorder (audio routing or recording)");
  return nil;
}

- (id) initWithURL: (NSURL *)URL settings: (NSDictionary *)settings
             error: (NSError **)error
{
  if (error != NULL) *error = AVUnsupportedBackendError(@"AVAudioRecorder");
  RELEASE(self);
  return nil;
}

@end

#endif
