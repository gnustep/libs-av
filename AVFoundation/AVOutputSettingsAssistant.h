/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVOutputSettingsAssistant_h_GNUSTEP_INCLUDE
#define _AVOutputSettingsAssistant_h_GNUSTEP_INCLUDE

#import <Foundation/NSObject.h>
#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVOutputSettingsAssistant : NSObject

/** Unavailable until a media processing backend is integrated. */
- (id) init;

/**
 * Returns an empty array because output settings discovery is not
 * implemented.
 */
+ (NSArray *) availableOutputSettingsPresets;

/**
 * Returns nil because output settings assistance for <var>preset</var> is
 * not implemented.
 */
+ (id) outputSettingsAssistantWithPreset: (NSString *)preset;

@end

#endif

#endif
