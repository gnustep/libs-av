/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVSpeechSynthesisVoice_h_GNUSTEP_INCLUDE
#define _AVSpeechSynthesisVoice_h_GNUSTEP_INCLUDE

#import <Foundation/NSObject.h>
#import <Foundation/NSArray.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVSpeechSynthesisVoice : NSObject

/**
 * Returns an empty array because no speech synthesis backend is available.
 */
+ (NSArray *) speechVoices;

/**
 * Returns nil because voice lookup for <var>language</var> requires an
 * unavailable speech synthesis backend.
 */
+ (id) voiceWithLanguage: (NSString *)language;

/**
 * Returns nil because voice lookup for <var>identifier</var> requires an
 * unavailable speech synthesis backend.
 */
+ (id) voiceWithIdentifier: (NSString *)identifier;

@end

#endif

#endif
