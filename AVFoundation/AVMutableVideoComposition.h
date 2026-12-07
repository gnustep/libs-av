/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVMutableVideoComposition_h_GNUSTEP_INCLUDE
#define _AVMutableVideoComposition_h_GNUSTEP_INCLUDE

#import <AVFoundation/AVVideoComposition.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVMutableVideoComposition : AVVideoComposition

+ (id) videoComposition;
- (void) setInstructions: (NSArray *)instructions;
- (void) setFrameDuration: (CMTime)duration;
- (void) setRenderSize: (NSSize)size;
- (void) setRenderScale: (float)scale;
@end

#endif

#endif
