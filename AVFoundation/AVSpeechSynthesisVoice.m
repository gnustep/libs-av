/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import "GSAVSpeechPrivate.h"
#include <math.h>
#if !defined(_WIN32)
#include <dlfcn.h>
#endif

/* Public libespeak-ng.so.1 ABI (speak_lib.h). Only the leading fields of
 * library-owned voice records are read. Events are a contiguous array. */
typedef struct
{
  const char *name, *languages, *identifier;
} SpeechVoice;

typedef struct
{
  int type;
  unsigned int identifier;
  int position, length, milliseconds, sample;
  void *context;
  union { int number; const char *name; char phoneme[8]; } detail;
} SpeechEvent;

enum { SpeechSync = 2, SpeechDontExit = 0x8000, SpeechUTF8 = 1,
       SpeechWord = 1, SpeechRate = 1, SpeechVolume = 2, SpeechPitch = 3 };

static int (*initializeEngine)(int, int, const char *, int);
static const SpeechVoice **(*listVoices)(void *);
static int (*selectVoice)(const char *);
static int (*setParameter)(int, int, int);
static void (*setCallback)(int (*)(short *, int, SpeechEvent *));
static int (*synthesize)(const void *, size_t, unsigned int, int,
                         unsigned int, unsigned int, unsigned int *, void *);
static NSArray *voices;
static int frequency;

/* eSpeak has one process-wide synchronous engine. Serialize rendering only,
 * leaving playback and user callbacks outside the lock. */
static GSAVSpeechJob *rendering;
static int
collectSamples(short *pcm, int count, SpeechEvent *events)
{
  GSAVSpeechJob *job = rendering;
  SpeechEvent *event;

  if (job == nil || [job->owner _speechCancelled]) return 1;
  if (pcm != NULL && count > 0)
    [job->samples appendBytes: pcm length: count * sizeof(short)];
  for (event = events; event && event->type; event++)
    {
      if (event->type == SpeechWord && event->position > 0
          && event->length > 0 && event->milliseconds >= 0)
        {
          GSAVSpeechWord word;
          word.frame = (uint64_t)event->milliseconds * frequency / 1000;
          word.range = NSMakeRange(event->position - 1, event->length);
          [job->words appendBytes: &word length: sizeof(word)];
        }
    }
  return 0;
}

static BOOL
loadEngine(void)
{
#if !defined(_WIN32)
  void *library = dlopen("libespeak-ng.so.1", RTLD_NOW | RTLD_LOCAL);
  if (!library) library = dlopen("libespeak-ng.dylib", RTLD_NOW | RTLD_LOCAL);
  if (!library) return NO;
#define LOAD(target, symbol) \
  if ((target = dlsym(library, "espeak_" #symbol)) == NULL) \
    { dlclose(library); return NO; }
  LOAD(initializeEngine, Initialize)
  LOAD(listVoices, ListVoices)
  LOAD(selectVoice, SetVoiceByName)
  LOAD(setParameter, SetParameter)
  LOAD(setCallback, SetSynthCallback)
  LOAD(synthesize, Synth)
#undef LOAD
  frequency = initializeEngine(SpeechSync, 40, NULL, SpeechDontExit);
  if (frequency <= 0) return NO;
  setCallback(collectSamples);
  return YES;
#else
  return NO;
#endif
}

@implementation AVSpeechSynthesisVoice

+ (void) initialize
{
  if (self == [AVSpeechSynthesisVoice class])
    {
      NSMutableArray *result = [NSMutableArray array];
      const SpeechVoice **list = loadEngine() ? listVoices(NULL) : NULL;
      for (; list && *list; list++)
        {
          const SpeechVoice *info = *list;
          AVSpeechSynthesisVoice *voice;
          if (!info->languages || !info->languages[0] || !info->name
              || !info->identifier || !strncmp(info->identifier, "mb/", 3))
            continue;
          voice = [[self alloc] init];
          voice->_name = [[NSString alloc] initWithUTF8String: info->name];
          /* Each language tag is prefixed by a priority byte. */
          voice->_language = [[NSString alloc] initWithUTF8String:
            info->languages + 1];
          voice->_identifier = [[NSString alloc] initWithFormat:
            @"org.espeak-ng.%s", info->identifier];
          [result addObject: voice];
          RELEASE(voice);
        }
      voices = [result copy];
    }
}

+ (NSArray *) speechVoices
{
  return voices;
}

+ (NSString *) currentLanguageCode
{
  NSArray *preferred = [NSLocale preferredLanguages];
  return [preferred count] ? [preferred objectAtIndex: 0] : @"en-US";
}

+ (id) voiceWithLanguage: (NSString *)language
{
  NSString *tag = [[language lowercaseString]
    stringByReplacingOccurrencesOfString: @"_" withString: @"-"];
  NSString *base = [[tag componentsSeparatedByString: @"-"] firstObject];
  AVSpeechSynthesisVoice *voice, *fallback = nil;

  if (language == nil)
    {
      voice = [self voiceWithLanguage: [self currentLanguageCode]];
      if (!voice) voice = [self voiceWithLanguage: @"en-US"];
      return voice ? voice : [voices firstObject];
    }
  for (voice in voices)
    {
      NSString *candidate = [[voice language] lowercaseString];
      if ([tag isEqual: candidate]) return voice;
      if ([base isEqual: candidate] || (!fallback &&
          [candidate hasPrefix: [base stringByAppendingString: @"-"]]))
        fallback = voice;
    }
  return fallback;
}

+ (id) voiceWithIdentifier: (NSString *)identifier
{
  AVSpeechSynthesisVoice *voice;
  for (voice in voices)
    if ([[voice identifier] isEqual: identifier]) return voice;
  return nil;
}

- (NSString *) name { return _name; }
- (NSString *) language { return _language; }
- (NSString *) identifier { return _identifier; }

- (void) dealloc
{
  RELEASE(_name);
  RELEASE(_language);
  RELEASE(_identifier);
  DEALLOC
}
@end

BOOL
GSAVRenderSpeech(GSAVSpeechJob *job)
{
  AVSpeechUtterance *u = job->utterance;
  AVSpeechSynthesisVoice *voice = [u voice];
  const char *text = [[u speechString] UTF8String];
  float rate = fminf(1, fmaxf(0, [u rate]));
  int speed = rate <= 0.5f ? 80 + rate * 190 : 175 + (rate - 0.5f) * 550;
  int pitch = 50 * fminf(1.98, fmaxf(0.5, [u pitchMultiplier]));
  int volume = 100 * fminf(1, fmaxf(0, [u volume]));
  int result;

  if (!voice) voice = [AVSpeechSynthesisVoice voiceWithLanguage: nil];
  if (![voice name] || !text) return NO;
  job->sampleRate = frequency;
  if (!*text) return YES;
  @synchronized([AVSpeechSynthesisVoice class])
    {
      if ([job->owner _speechCancelled]
          || selectVoice([[voice name] UTF8String])
          || setParameter(SpeechRate, speed, 0)
          || setParameter(SpeechPitch, pitch, 0)
          || setParameter(SpeechVolume, volume, 0))
        return NO;
      rendering = job;
      @try
        {
          result = synthesize(text, strlen(text) + 1, 0, 1, 0,
                              SpeechUTF8, NULL, job);
        }
      @finally
        {
          rendering = nil;
        }
    }
  return result == 0;
}
