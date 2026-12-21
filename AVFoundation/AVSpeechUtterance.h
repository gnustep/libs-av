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

extern const float AVSpeechUtteranceMinimumSpeechRate;
extern const float AVSpeechUtteranceMaximumSpeechRate;
extern const float AVSpeechUtteranceDefaultSpeechRate;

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

/**
 * Returns an autoreleased utterance containing a copy of <var>string</var>.
 */
+ (id) speechUtteranceWithString: (NSString *)string;

/**
 * Initializes an utterance containing a copy of <var>string</var>.
 */
- (id) initWithString: (NSString *)string;

/**
 * Returns the text of the utterance.
 */
- (NSString *) speechString;

/**
 * Sets the utterance text to <var>value</var>.
 */
- (void) setSpeechString: (NSString *)value;

/**
 * Returns the voice selected for the utterance.
 */
- (id) voice;

/**
 * Sets the utterance voice to <var>value</var>.
 */
- (void) setVoice: (id)value;

/**
 * Returns the configured speech rate.
 */
- (float) rate;

/**
 * Sets the configured speech rate to <var>value</var>.
 */
- (void) setRate: (float)value;

/**
 * Returns the speech pitch multiplier.
 */
- (float) pitchMultiplier;

/**
 * Sets the speech pitch multiplier to <var>value</var>.
 */
- (void) setPitchMultiplier: (float)value;

/**
 * Returns the playback volume, where 0.0 is silent and 1.0 is full volume.
 */
- (float) volume;

/**
 * Sets the configured speech volume to <var>value</var>.
 */
- (void) setVolume: (float)value;

/**
 * Returns the delay before the utterance in seconds.
 */
- (NSTimeInterval) preUtteranceDelay;

/**
 * Sets the delay before speaking, in seconds to <var>value</var>.
 */
- (void) setPreUtteranceDelay: (NSTimeInterval)value;

/**
 * Returns the delay after the utterance in seconds.
 */
- (NSTimeInterval) postUtteranceDelay;

/**
 * Sets the delay after speaking, in seconds to <var>value</var>.
 */
- (void) setPostUtteranceDelay: (NSTimeInterval)value;

@end

#endif

#endif
