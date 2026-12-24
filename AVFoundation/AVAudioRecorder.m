/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import "GSAVRunLoopTimer.h"
#import <AVFoundation/AVAudioRecorder.h>
#import <AVFoundation/AVAudioApplication.h>
#import <AVFoundation/AVAudioFile.h>
#import <AVFoundation/AVAudioPCMBuffer.h>
#import <AVFoundation/AVAudioSession.h>
#import <AVFoundation/GSAVMediaSettings.h>
#import <AVFoundation/AVAudioTypes.h>
#import "GSAVMediaBackendPrivate.h"
#ifdef AVFOUNDATION_HAVE_SDL
#include <SDL.h>
#endif

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVAudioRecorder
@synthesize url = _url;
@synthesize settings = _settings;
@synthesize error = _error;

- (id) initWithURL: (NSURL *)URL
         settings: (NSDictionary *)settings
            error: (NSError **)error
{
  if (error)
    *error = nil;
#ifndef AVFOUNDATION_HAVE_SDL
  if (error) *error = GSAVMediaError(@"SDL capture unavailable", 0);
  RELEASE(self);
  return nil;
#endif
  if ((self = [super init]))
    {
      _rate = [settings objectForKey: AVSampleRateKey]
                ? [[settings objectForKey: AVSampleRateKey] intValue]
                : [(AVAudioSession *)[AVAudioSession sharedInstance] sampleRate];
      _channels = [settings objectForKey: AVNumberOfChannelsKey]
                    ? [[settings objectForKey: AVNumberOfChannelsKey] intValue]
                    : 1;
      NSNumber *bits = [settings objectForKey: AVLinearPCMBitDepthKey];
      NSNumber *floating = [settings objectForKey: AVLinearPCMIsFloatKey];
      if ((bits && [bits intValue] != 32) || (floating && ![floating boolValue])
          || ![URL isFileURL]
          || ![[[URL pathExtension] lowercaseString] isEqual: @"wav"]
          || _rate < 8000 || _rate > 192000 || _channels < 1 || _channels > 8
          || ([settings objectForKey: AVFormatIDKey] &&
              [[settings objectForKey: AVFormatIDKey] unsignedIntValue]
                != 0x6c70636d))
        {
          if (error)
            *error = GSAVMediaError(
              @"Recording requires a local 32-bit float PCM WAV destination and valid rate and channels",
              0);
          RELEASE(self);
          return nil;
        }
      ASSIGNCOPY(_url, URL);
      _settings = [[NSDictionary alloc]
        initWithObjectsAndKeys: [NSNumber numberWithInt: _rate], AVSampleRateKey,
                               [NSNumber numberWithInt: _channels],
                               AVNumberOfChannelsKey, @32, AVLinearPCMBitDepthKey,
                               [NSNumber numberWithBool: YES],
                               AVLinearPCMIsFloatKey, nil];
    }
  return self;
}

- (BOOL) prepareToRecord
{
  if (_device)
    return YES;
  if (!_url)
    return NO;
#ifdef AVFOUNDATION_HAVE_SDL
  SDL_AudioSpec spec = { 0 };
  spec.freq = _rate;
  spec.channels = _channels;
  spec.format = AUDIO_F32SYS;
  spec.samples = 512;
  if (SDL_InitSubSystem(SDL_INIT_AUDIO) == 0)
    {
      _device = SDL_OpenAudioDevice(NULL, 1, &spec, NULL, 0);
      if (_device)
        {
          NSError *error = nil;
          _file = [[AVAudioFile alloc] initForWriting: _url
                                             settings: _settings
                                                error:&error];
          ASSIGN(_error, error);
          if (_file)
            {
              _frames = 0;
              return YES;
            }
          [self stop];
          return NO;
        }
      SDL_QuitSubSystem(SDL_INIT_AUDIO);
    }
  ASSIGN(_error,
         GSAVMediaError([NSString stringWithUTF8String: SDL_GetError()], 0));
#else
  ASSIGN(_error, GSAVMediaError(@"SDL capture unavailable", 0));
#endif
  return NO;
}

- (BOOL) record
{
  if (![self prepareToRecord])
    return NO;
#ifdef AVFOUNDATION_HAVE_SDL
  if (!_timer)
    _timer = RETAIN([GSAVRunLoopTimer schedule: 0.04
                                        target: self
                                      selector: @selector(_drain:)]);
  SDL_PauseAudioDevice(_device, 0);
#endif
  return YES;
}

- (void) _drain: (NSTimer *)timer
{
#ifdef AVFOUNDATION_HAVE_SDL
  if (!_device || !_file)
    return;
  float pcm[8192];
  unsigned int bytes;
  while ((bytes = SDL_DequeueAudio(
            _device, pcm, (8192 / _channels) * _channels * sizeof(float)))
         > 0)
    {
      int count = bytes / (sizeof(float) * _channels);
      BOOL muted = [[AVAudioApplication sharedInstance] isInputMuted];
      AVAudioPCMBuffer *buffer =
        [[AVAudioPCMBuffer alloc] initWithPCMFormat: [_file processingFormat]
                                      frameCapacity: count];
      [buffer setFrameLength: count];
      float **dest = [buffer floatChannelData];
      for (int f = 0; f < count; f++)
        for (int c = 0; c < _channels; c++)
          dest[c][f] = muted ? 0 : pcm[f * _channels + c];
      NSError *error = nil;
      BOOL ok = [_file writeFromBuffer: buffer error:&error];
      RELEASE(buffer);
      if (!ok)
        {
          ASSIGN(_error, error);
          break;
        }
      _frames += count;
    }
#endif
}

- (BOOL) isRecording
{
  return _timer != nil;
}

- (NSTimeInterval) currentTime
{
  long long frames = _frames;
#ifdef AVFOUNDATION_HAVE_SDL
  if (_device) frames += SDL_GetQueuedAudioSize(_device) / (_channels * sizeof(float));
#endif
  return _rate ? (double)frames / _rate : 0;
}

- (void) pause
{
#ifdef AVFOUNDATION_HAVE_SDL
  if (_device)
    {
      SDL_PauseAudioDevice(_device, 1);
      [self _drain: nil];
    }
#endif
  [_timer invalidate];
  DESTROY(_timer);
}

- (void) stop
{
  [self pause];
#ifdef AVFOUNDATION_HAVE_SDL
  if (_device)
    {
      SDL_CloseAudioDevice(_device);
      _device = 0;
      SDL_QuitSubSystem(SDL_INIT_AUDIO);
    }
#endif
  DESTROY(_file);
}

- (void) dealloc
{
  [self stop];
  RELEASE(_url);
  RELEASE(_settings);
  RELEASE(_error);
  DEALLOC
}

@end
#endif
