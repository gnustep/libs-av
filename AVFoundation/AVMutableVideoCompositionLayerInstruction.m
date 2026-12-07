/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVMutableVideoCompositionLayerInstruction.h>
#import <Foundation/Foundation.h>
#import "AVBackendPrivate.h"

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVMutableVideoCompositionLayerInstruction

- (id) init
{
  RELEASE(self);
  AVRaiseUnsupportedBackend(@"AVMutableVideoCompositionLayerInstruction"
    @" (media processing)");
  return nil;
}

@end

#endif
