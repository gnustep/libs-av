/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVOutputSettingsAssistant_h_GNUSTEP_INCLUDE
#define _AVOutputSettingsAssistant_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)
extern NSString *const AVOutputSettingsPreset640x480;
extern NSString *const AVOutputSettingsPreset960x540;
extern NSString *const AVOutputSettingsPreset1280x720;
extern NSString *const AVOutputSettingsPreset1920x1080;
extern NSString *const AVOutputSettingsPreset3840x2160;

@interface AVOutputSettingsAssistant : NSObject
{
  NSString *_preset;
}
@property (nonatomic, readonly) NSString *preset;

+ (NSArray *) availableOutputSettingsPresets;

+ (id) outputSettingsAssistantWithPreset: (NSString *)preset;

- (NSString *) outputFileType;

- (NSDictionary *) videoSettings;

- (NSDictionary *) audioSettings;
@end
#endif
#endif
