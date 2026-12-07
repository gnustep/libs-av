/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVSpeechUtterance_h_GNUSTEP_INCLUDE
#define _AVSpeechUtterance_h_GNUSTEP_INCLUDE

#import <Foundation/NSObject.h>
#import <Foundation/NSString.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVSpeechUtterance : NSObject
{
  NSString * _speechString;
  id _voice;
  float _rate;
  float _pitchMultiplier;
  float _volume;
  NSTimeInterval _preUtteranceDelay;
  NSTimeInterval _postUtteranceDelay;
}

+ (id) speechUtteranceWithString: (NSString *)string;
- (id) initWithString: (NSString *)string;
- (NSString *) speechString;
- (void) setSpeechString: (NSString *)value;
- (id) voice;
- (void) setVoice: (id)value;
- (float) rate;
- (void) setRate: (float)value;
- (float) pitchMultiplier;
- (void) setPitchMultiplier: (float)value;
- (float) volume;
- (void) setVolume: (float)value;
- (NSTimeInterval) preUtteranceDelay;
- (void) setPreUtteranceDelay: (NSTimeInterval)value;
- (NSTimeInterval) postUtteranceDelay;
- (void) setPostUtteranceDelay: (NSTimeInterval)value;

@end

#endif

#endif
