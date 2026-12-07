/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
 */
#import "AVAudioPlayer.h"
#import "AVAssetReader.h"
#import "AVAssetReaderTrackOutput.h"
#import "AVAudioTypes.h"
#include <string.h>
#import "AVMediaFormat.h"
#import "GSAVSampleBuffer.h"
#include <math.h>
#include <stdlib.h>
#include <unistd.h>
#ifdef AVFOUNDATION_HAVE_SDL
#include <SDL.h>
#endif

/* Only plain C state is accessed on the audio thread. The device lock protects
 * it from control operations. PCM storage stays alive until the device closes.
 */
typedef struct
{
  const float *samples;
  NSUInteger frames;
  NSUInteger position;
  float volume;
  int loops;
  BOOL playing;
} GSAVAudioPlayback;

#ifdef AVFOUNDATION_HAVE_SDL
static void
GSAVAudioCallback(void *context, Uint8 *stream, int length)
{
  GSAVAudioPlayback *state = context;
  float *output = (float *)stream;
  int i;
  SDL_memset(stream, 0, length);
  for (i = 0; i < length / (2 * sizeof(float)) && state->playing; i++)
    {
      if (state->position == state->frames)
        {
          if (state->loops == 0)
            {
              state->playing = NO;
              break;
            }
          if (state->loops > 0) state->loops--;
          state->position = 0;
        }
      output[2*i] = state->samples[2*state->position] * state->volume;
      output[2*i+1] = state->samples[2*state->position+1] * state->volume;
      state->position++;
    }
  if (state->position == state->frames && state->loops == 0)
    state->playing = NO;
}
#endif

@implementation AVAudioPlayer

- (void) _fail: (NSString *)message
{
  ASSIGN(_error, [NSError errorWithDomain: @"AVAudioPlayerErrorDomain" code: 1
    userInfo: [NSDictionary dictionaryWithObject: message
      forKey: NSLocalizedDescriptionKey]]);
}

- (BOOL) _decodeURL: (NSURL *)url
{
  AVAsset *asset;
  AVAssetReader *reader;
  AVAssetReaderTrackOutput *output;
  NSArray *tracks;
  NSMutableData *pcm;
  GSAVSampleBuffer *sample;
  NSError *error = nil;
  if (url == nil || ![url isFileURL])
    {
      [self _fail: @"AVAudioPlayer requires a local audio file or audio data."];
      return NO;
    }
  asset = [AVAsset assetWithURL: url];
  tracks = [asset tracksWithMediaType: AVMediaTypeAudio];
  if ([tracks count] == 0)
    {
      [self _fail: @"No decodable audio track (check the file and FFmpeg support)."];
      return NO;
    }
  reader = [[AVAssetReader alloc] initWithAsset: asset error: &error];
  output = [[AVAssetReaderTrackOutput alloc]
    initWithTrack: [tracks objectAtIndex: 0]
    outputSettings: [NSDictionary dictionaryWithObjectsAndKeys:
      [NSNumber numberWithInt: 48000], AVSampleRateKey,
      [NSNumber numberWithInt: 2], AVNumberOfChannelsKey, nil]];
  [reader addOutput: output];
  pcm = [NSMutableData new];
  if ([reader startReading])
    {
      while (YES)
        {
          NSAutoreleasePool *pool = [NSAutoreleasePool new];
          sample = [output copyNextSampleBuffer];
          if (sample != nil) [pcm appendData: [sample data]];
          [sample release];
          [pool drain];
          if (sample == nil) break;
        }
    }
  if ([reader status] != AVAssetReaderStatusCompleted || [pcm length] == 0)
    {
      error = [reader error] ?: error;
      [self _fail: error ? [error localizedDescription] : @"Unable to decode audio."];
    }
  else
    {
      _pcm = [pcm copy];
      _playback = calloc(1, sizeof(GSAVAudioPlayback));
      if (_playback != NULL)
        {
          GSAVAudioPlayback *state = _playback;
          state->samples = [_pcm bytes];
          state->frames = [_pcm length] / (2 * sizeof(float));
          state->volume = _volume;
        }
      else [self _fail: @"Unable to allocate audio playback state."];
    }
  [pcm release];
  [output release];
  [reader release];
  return _playback != NULL;
}

- (id) initWithContentsOfURL: (NSURL *)url error: (NSError **)outError
{
  if ((self = [super init]))
    {
      ASSIGN(_url, url);
      _volume = 1.0;
      if (![self _decodeURL: url])
        {
          if (outError) *outError = [[_error retain] autorelease];
          [self release];
          return nil;
        }
    }
  return self;
}

- (id) initWithData: (NSData *)data error: (NSError **)outError
{
  if ((self = [super init]))
    {
      NSString *template = [NSTemporaryDirectory()
        stringByAppendingPathComponent: @"gsav-audio-XXXXXX"];
      char *path = strdup([template fileSystemRepresentation]);
      int fd = path ? mkstemp(path) : -1;
      BOOL decoded = NO;
      _volume = 1.0;
      ASSIGNCOPY(_data, data);
      if (fd >= 0)
        {
          NSString *file = [[NSFileManager defaultManager]
            stringWithFileSystemRepresentation: path length: strlen(path)];
          close(fd);
          if ([_data writeToFile: file atomically: NO])
            decoded = [self _decodeURL: [NSURL fileURLWithPath: file]];
          unlink(path);
        }
      free(path);
      if (!decoded)
        {
          if (!_error) [self _fail: @"Unable to read audio data."];
          if (outError) *outError = [[_error retain] autorelease];
          [self release];
          return nil;
        }
    }
  return self;
}

- (void) _lock
{
#ifdef AVFOUNDATION_HAVE_SDL
  if (_device) SDL_LockAudioDevice(_device);
#endif
}
- (void) _unlock
{
#ifdef AVFOUNDATION_HAVE_SDL
  if (_device) SDL_UnlockAudioDevice(_device);
#endif
}

- (BOOL) prepareToPlay
{
#ifdef AVFOUNDATION_HAVE_SDL
  SDL_AudioSpec desired;
  if (_device) return YES;
  if (!_playback) return NO;
  if (!_audioInitialized)
    {
      if (SDL_InitSubSystem(SDL_INIT_AUDIO) != 0)
        {
          [self _fail: [NSString stringWithUTF8String: SDL_GetError()]];
          return NO;
        }
      _audioInitialized = YES;
    }
  SDL_zero(desired);
  desired.freq = 48000;
  desired.format = AUDIO_F32SYS;
  desired.channels = 2;
  desired.samples = 1024;
  desired.callback = GSAVAudioCallback;
  desired.userdata = _playback;
  _device = SDL_OpenAudioDevice(NULL, 0, &desired, NULL, 0);
  if (!_device)
    {
      [self _fail: [NSString stringWithUTF8String: SDL_GetError()]];
      return NO;
    }
  DESTROY(_error);
  return YES;
#else
  [self _fail: @"AVAudioPlayer was built without SDL2 audio output support."];
  return NO;
#endif
}

- (BOOL) play
{
  GSAVAudioPlayback *state = _playback;
  if (![self prepareToPlay]) return NO;
  [self _lock];
  if (!state->playing)
    {
      if (state->position >= state->frames)
        {
          state->position = 0;
          state->loops = _numberOfLoops;
        }
      state->playing = YES;
    }
  [self _unlock];
#ifdef AVFOUNDATION_HAVE_SDL
  SDL_PauseAudioDevice(_device, 0);
#endif
  return YES;
}

- (void) pause
{
#ifdef AVFOUNDATION_HAVE_SDL
  if (_device) SDL_PauseAudioDevice(_device, 1);
#endif
  [self _lock];
  if (_playback) ((GSAVAudioPlayback *)_playback)->playing = NO;
  [self _unlock];
}

- (void) stop
{
  [self pause];
#ifdef AVFOUNDATION_HAVE_SDL
  if (_device) SDL_CloseAudioDevice(_device);
  _device = 0;
  if (_audioInitialized) SDL_QuitSubSystem(SDL_INIT_AUDIO);
  _audioInitialized = NO;
#endif
}

- (BOOL) isPlaying
{
  BOOL playing;
  [self _lock];
  playing = _playback && ((GSAVAudioPlayback *)_playback)->playing;
  [self _unlock];
  return playing;
}
- (NSTimeInterval) duration
{
  return _playback ? ((GSAVAudioPlayback *)_playback)->frames / 48000.0 : 0;
}
- (NSTimeInterval) currentTime
{
  double time;
  [self _lock];
  time = _playback ? ((GSAVAudioPlayback *)_playback)->position / 48000.0 : 0;
  [self _unlock];
  return time;
}
- (void) setCurrentTime: (NSTimeInterval)time
{
  if (!isfinite(time)) return;
  [self _lock];
  if (_playback)
    ((GSAVAudioPlayback *)_playback)->position =
      (NSUInteger)(fmax(0, fmin(time, [self duration])) * 48000.0);
  [self _unlock];
}
- (NSURL *) url { return _url; }
- (NSData *) data { return _data; }
- (NSError *) error { return _error; }
- (float) volume { return _volume; }
- (void) setVolume: (float)volume
{
  if (!isfinite(volume)) return;
  _volume = fmaxf(0, fminf(volume, 1));
  [self _lock];
  if (_playback) ((GSAVAudioPlayback *)_playback)->volume = _volume;
  [self _unlock];
}
- (int) numberOfLoops { return _numberOfLoops; }
- (void) setNumberOfLoops: (int)loops
{
  _numberOfLoops = loops;
  [self _lock];
  if (_playback) ((GSAVAudioPlayback *)_playback)->loops = loops;
  [self _unlock];
}
- (void) dealloc
{
  [self stop];
  free(_playback);
  RELEASE(_pcm);
  RELEASE(_url);
  RELEASE(_data);
  RELEASE(_error);
  [super dealloc];
}
@end
