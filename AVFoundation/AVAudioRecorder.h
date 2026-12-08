/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVAudioRecorder_h_GNUSTEP_INCLUDE
#define _AVAudioRecorder_h_GNUSTEP_INCLUDE

#import <Foundation/NSObject.h>
#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVAudioRecorder : NSObject

/** Unavailable until a audio routing or recording backend is integrated. */
- (id) init;

/**
 * Returns nil and supplies an unsupported-backend error through
 * <var>error</var> when non-NULL; audio recording is not implemented.
 */
- (id) initWithURL: (NSURL *)URL settings: (NSDictionary *)settings
             error: (NSError **)error;

@end

#endif

#endif
