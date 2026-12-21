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
{
  NSString *_name;
  NSString *_language;
  NSString *_identifier;
}

/** Installed eSpeak NG voices, or an empty list without the runtime. */
+ (NSArray *) speechVoices;
+ (NSString *) currentLanguageCode;
/** Matches a language tag, falling back to its base language. Nil selects
 * the preferred system language or a default installed voice. */
+ (id) voiceWithLanguage: (NSString *)language;
+ (id) voiceWithIdentifier: (NSString *)identifier;
- (NSString *) name;
- (NSString *) language;
- (NSString *) identifier;
@end

#endif
#endif
