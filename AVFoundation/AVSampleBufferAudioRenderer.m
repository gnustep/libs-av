/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVSampleBufferAudioRenderer.h>
#import <AVFoundation/GSAVSampleBuffer.h>
#import "GSAVMediaBackendPrivate.h"
#ifdef AVFOUNDATION_HAVE_SDL
#include <SDL.h>
#endif

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVSampleBufferAudioRenderer
@synthesize error = _error;

- (BOOL) enqueueSampleBuffer: (GSAVSampleBuffer *)sample
{
#ifdef AVFOUNDATION_HAVE_SDL
  if ([sample isCompressed] || ![sample sampleRate] || [sample channelCount] < 1
      || [sample channelCount] > 8 || ![self isReadyForMoreMediaData])
    return NO;
  if (!_device)
    {
      SDL_AudioSpec spec = { 0 };
      spec.freq = _rate = [sample sampleRate];
      spec.channels = _channels = [sample channelCount];
      spec.format = AUDIO_F32SYS;
      spec.samples = 512;
      if (SDL_InitSubSystem(SDL_INIT_AUDIO) == 0)
        {
          _device = SDL_OpenAudioDevice(NULL, 0, &spec, NULL, 0);
          if (!_device)
            SDL_QuitSubSystem(SDL_INIT_AUDIO);
        }
      if (!_device)
        {
          ASSIGN(_error, GSAVMediaError(
                           [NSString stringWithUTF8String: SDL_GetError()], 0));
          return NO;
        }
    }
  if (_rate != [sample sampleRate] || _channels != [sample channelCount])
    return NO;
  NSData *pcm = [sample data];
  if ([pcm length] > UINT_MAX
      || SDL_QueueAudio(_device, [pcm bytes], [pcm length]) != 0)
    return NO;
  SDL_PauseAudioDevice(_device, _paused);
  DESTROY(_error);
  return YES;
#else
  ASSIGN(_error, GSAVMediaError(@"SDL audio unavailable", 0));
  return NO;
#endif
}

- (void) setPaused: (BOOL)paused
{
  _paused = paused;
#ifdef AVFOUNDATION_HAVE_SDL
  if (_device)
    SDL_PauseAudioDevice(_device, paused);
#endif
}

- (BOOL) isReadyForMoreMediaData
{
#ifdef AVFOUNDATION_HAVE_SDL
  return !_device
         || SDL_GetQueuedAudioSize(_device)
              < 2 * _rate * _channels * sizeof(float);
#else
  return NO;
#endif
}

- (void) flush
{
#ifdef AVFOUNDATION_HAVE_SDL
  if (_device)
    {
      SDL_CloseAudioDevice(_device);
      SDL_QuitSubSystem(SDL_INIT_AUDIO);
      _device = 0;
    }
#endif
}

- (void) dealloc
{
  [self flush];
  RELEASE(_error);
  DEALLOC
}

@end
#endif
