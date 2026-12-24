/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVPlayerItemSampleBufferOutput.h>
#import <AVFoundation/GSAVSampleBuffer.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVPlayerItemSampleBufferOutput

- (GSAVSampleBuffer *) copySampleBufferForItemTime: (CMTime)time
{
  return [self copySampleBufferForItemTime: time itemTimeForDisplay: NULL];
}

@end
#endif
