/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVAudioSession.h>
#import "GSAVMediaBackendPrivate.h"
#ifdef AVFOUNDATION_HAVE_SDL
#include <SDL.h>
#endif

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)
NSString *const AVAudioSessionCategoryAmbient = @"AVAudioSessionCategoryAmbient";
NSString *const AVAudioSessionCategoryPlayback
  = @"AVAudioSessionCategoryPlayback";
NSString *const AVAudioSessionCategoryRecord = @"AVAudioSessionCategoryRecord";
NSString *const AVAudioSessionCategoryPlayAndRecord
  = @"AVAudioSessionCategoryPlayAndRecord";

@implementation AVAudioSession
@synthesize category = _category;
@synthesize active = _active;
@synthesize sampleRate = _sampleRate;

- (id) init
{
  if ((self = [super init]))
    {
      _category = [AVAudioSessionCategoryAmbient copy];
      _sampleRate = 44100;
    }
  return self;
}

+ (id) sharedInstance
{
  static id instance = nil;
  @synchronized(self)
  {
    if (!instance)
      instance = [self new];
  }
  return instance;
}

- (BOOL) setCategory: (NSString *)category error: (NSError **)error
{
  if (error)
    *error = nil;
  if (![[NSArray arrayWithObjects: AVAudioSessionCategoryAmbient,
                                  AVAudioSessionCategoryPlayback,
                                  AVAudioSessionCategoryRecord,
                                  AVAudioSessionCategoryPlayAndRecord, nil]
        containsObject: category])
    {
      if (error)
        *error = GSAVMediaError(@"Unknown audio session category", 0);
      return NO;
    }
  ASSIGNCOPY(_category, category);
  return YES;
}

- (BOOL) setPreferredSampleRate: (double)rate error: (NSError **)error
{
  if (error)
    *error = nil;
  if (!(rate >= 8000 && rate <= 192000))
    {
      if (error)
        *error = GSAVMediaError(@"Invalid sample rate", 0);
      return NO;
    }
  _sampleRate = rate;
  return YES;
}

- (BOOL) setActive: (BOOL)active error: (NSError **)error
{
  if (error)
    *error = nil;
  if (_active == active)
    return YES;
#ifdef AVFOUNDATION_HAVE_SDL
  if (active && SDL_InitSubSystem(SDL_INIT_AUDIO) != 0)
    {
      if (error)
        *error
          = GSAVMediaError([NSString stringWithUTF8String: SDL_GetError()], 0);
      return NO;
    }
  if (!active)
    SDL_QuitSubSystem(SDL_INIT_AUDIO);
  _active = active;
  return YES;
#else
  if (error)
    *error = GSAVMediaError(@"SDL audio unavailable", 0);
  return NO;
#endif
}

- (NSArray *) availableInputs
{
  NSMutableArray *names = [NSMutableArray array];
#ifdef AVFOUNDATION_HAVE_SDL
  if (SDL_InitSubSystem(SDL_INIT_AUDIO) == 0)
    {
      for (int i = 0; i < SDL_GetNumAudioDevices(1); i++)
        {
          const char *name = SDL_GetAudioDeviceName(i, 1);
          if (name)
            [names addObject: [NSString stringWithUTF8String: name]];
        }
      SDL_QuitSubSystem(SDL_INIT_AUDIO);
    }
#endif
  return names;
}

- (BOOL) isInputAvailable
{
  return [[self availableInputs] count] > 0;
}

- (void) dealloc
{
  [self setActive: NO error: NULL];
  RELEASE(_category);
  DEALLOC
}

@end
#endif
