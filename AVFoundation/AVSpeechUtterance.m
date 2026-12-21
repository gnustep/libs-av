/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVSpeechUtterance.h>
#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

const float AVSpeechUtteranceMinimumSpeechRate = 0.0f;
const float AVSpeechUtteranceMaximumSpeechRate = 1.0f;
const float AVSpeechUtteranceDefaultSpeechRate = 0.5f;

@implementation AVSpeechUtterance

- (id) init
{
  self = [super init];
  if (self != nil)
    {
      _rate = AVSpeechUtteranceDefaultSpeechRate;
      _pitchMultiplier = 1.0f;
      _volume = 1.0f;
      _preUtteranceDelay = 0.0;
      _postUtteranceDelay = 0.0;
    }
  return self;
}

- (NSString *) speechString
{
  return _speechString;
}

- (void) setSpeechString: (NSString *)value
{
  ASSIGNCOPY(_speechString, value);
}

- (id) voice
{
  return _voice;
}

- (void) setVoice: (id)value
{
  ASSIGN(_voice, value);
}

- (float) rate
{
  return _rate;
}

- (void) setRate: (float)value
{
  _rate = value;
}

- (float) pitchMultiplier
{
  return _pitchMultiplier;
}

- (void) setPitchMultiplier: (float)value
{
  _pitchMultiplier = value;
}

- (float) volume
{
  return _volume;
}

- (void) setVolume: (float)value
{
  _volume = value;
}

- (NSTimeInterval) preUtteranceDelay
{
  return _preUtteranceDelay;
}

- (void) setPreUtteranceDelay: (NSTimeInterval)value
{
  _preUtteranceDelay = value;
}

- (NSTimeInterval) postUtteranceDelay
{
  return _postUtteranceDelay;
}

- (void) setPostUtteranceDelay: (NSTimeInterval)value
{
  _postUtteranceDelay = value;
}

- (void) dealloc
{
  RELEASE(_speechString);
  RELEASE(_voice);
  DEALLOC
}

+ (id) speechUtteranceWithString: (NSString *)string
{
  return AUTORELEASE([[self alloc] initWithString: string]);
}

- (id) initWithString: (NSString *)string
{
  self = [self init];
  if (self != nil)
    {
      ASSIGNCOPY(_speechString, string);
    }
  return self;
}

@end

#endif
