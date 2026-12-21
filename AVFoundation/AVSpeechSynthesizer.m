/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import "GSAVSpeechPrivate.h"
#import <AVFoundation/AVError.h>
#include <math.h>
#ifdef AVFOUNDATION_HAVE_SDL
#include <SDL.h>
#endif

@implementation GSAVSpeechJob
- (void) dealloc
{
  RELEASE(utterance);
  RELEASE(samples);
  RELEASE(words);
  if (callback) Block_release(callback);
  DEALLOC
}
@end

#define Notify(event) [self _notify: @selector(speechSynthesizer:event:)]

@implementation AVSpeechSynthesizer

- (id) init
{
  self = [super init];
  if (self) _queue = [[NSMutableArray alloc] init];
  return self;
}

- (void) dealloc
{
  RELEASE(_queue);
  RELEASE(_error);
  DEALLOC
}

- (void) setDelegate: (id<AVSpeechSynthesizerDelegate>)delegate
{
  @synchronized(self) { _delegate = delegate; }
}

- (id<AVSpeechSynthesizerDelegate>) delegate
{
  @synchronized(self) { return _delegate; }
}

- (NSError *) error
{
  @synchronized(self) { return AUTORELEASE(RETAIN(_error)); }
}

- (void) _fail: (NSString *)message
{
  @synchronized(self)
    {
      ASSIGN(_error, [NSError errorWithDomain: AVFoundationErrorDomain
        code: AVErrorUnknown userInfo: [NSDictionary dictionaryWithObject:
        message forKey: NSLocalizedDescriptionKey]]);
    }
}

- (BOOL) isSpeaking
{
  @synchronized(self) { return [_queue count] > (_cancelled ? 1 : 0); }
}

- (BOOL) isPaused
{
  @synchronized(self) { return _paused; }
}

- (BOOL) _speechCancelled
{
  @synchronized(self) { return _cancelled; }
}

- (void) _deliver: (NSArray *)event
{
  id delegate = [self delegate];
  SEL selector = NSSelectorFromString([event objectAtIndex: 0]);
  AVSpeechUtterance *u = [event objectAtIndex: 1];
  if (![delegate respondsToSelector: selector]) return;
  if ([event count] == 3)
    [delegate speechSynthesizer: self willSpeakRangeOfSpeechString:
      [[event objectAtIndex: 2] rangeValue] utterance: u];
  else
    [delegate performSelector: selector withObject: self withObject: u];
}

/* Called with the queue locked. Always defer, including on the main thread,
 * so delegates can enqueue or stop without reentering a state transition. */
- (void) _notify: (SEL)selector range: (NSValue *)range
{
  GSAVSpeechJob *job = [_queue firstObject];
  if (!_delegate || !job) return;
  [self performSelectorOnMainThread: @selector(_deliver:)
    withObject: [NSArray arrayWithObjects: NSStringFromSelector(selector),
      job->utterance, range, nil] waitUntilDone: NO];
}

- (void) _notify: (SEL)selector
{
  [self _notify: selector range: nil];
}

- (BOOL) pauseSpeakingAtBoundary: (AVSpeechBoundary)boundary
{
  @synchronized(self)
    {
      if (_cancelled || ![self isSpeaking] || _paused || _pauseAtWord || _stopAtWord)
        return NO;
      if (boundary == AVSpeechBoundaryWord) _pauseAtWord = YES;
      else
        {
          _paused = YES;
          Notify(didPauseSpeechUtterance);
        }
      return YES;
    }
}

- (BOOL) continueSpeaking
{
  @synchronized(self)
    {
      if (!_paused) return NO;
      _paused = NO;
      Notify(didContinueSpeechUtterance);
      return YES;
    }
}

- (BOOL) stopSpeakingAtBoundary: (AVSpeechBoundary)boundary
{
  @synchronized(self)
    {
      if (![self isSpeaking]) return NO;
      /* The active job belongs to the worker until its device is closed. */
      [_queue removeObjectsInRange: NSMakeRange(1, [_queue count] - 1)];
      _stopAtWord = boundary == AVSpeechBoundaryWord && !_paused && !_cancelled;
      _cancelled = !_stopAtWord;
      _paused = _pauseAtWord = NO;
      return YES;
    }
}

- (void) _enqueue: (AVSpeechUtterance *)utterance
         callback: (AVSpeechSynthesizerBufferCallback)callback
{
  GSAVSpeechJob *job;
  if (![utterance speechString])
    [NSException raise: NSInvalidArgumentException format: @"Missing speech text"];
  job = AUTORELEASE([[GSAVSpeechJob alloc] init]);
  job->utterance = RETAIN(utterance);
  job->owner = self;
  if (callback) job->callback = Block_copy(callback);
  @synchronized(self)
    {
      [_queue addObject: job];
      if ([_queue count] == 1)
        {
          DESTROY(_error);
          [NSThread detachNewThreadSelector: @selector(_runSpeech:)
                                   toTarget: self withObject: nil];
        }
    }
}

- (void) speakUtterance: (AVSpeechUtterance *)utterance
{
  [self _enqueue: utterance callback: NULL];
}

- (void) writeUtterance: (AVSpeechUtterance *)utterance
       toBufferCallback: (AVSpeechSynthesizerBufferCallback)callback
{
  if (!callback)
    [NSException raise: NSInvalidArgumentException format: @"Missing speech callback"];
  [self _enqueue: utterance callback: callback];
}

- (BOOL) _delay: (NSTimeInterval)seconds
{
  if (!isfinite(seconds)) seconds = 0;
  while (seconds > 0 || [self isPaused])
    {
      BOOL paused = [self isPaused];
      NSTimeInterval interval = paused ? 0.01 : MIN(seconds, 0.01);
      if ([self _speechCancelled]) return NO;
      [NSThread sleepForTimeInterval: interval];
      if (!paused) seconds -= interval;
    }
  return ![self _speechCancelled];
}

- (void) _boundary
{
  @synchronized(self)
    {
      if (_stopAtWord) _cancelled = YES;
      else if (_pauseAtWord)
        {
          _pauseAtWord = NO;
          _paused = YES;
          Notify(didPauseSpeechUtterance);
        }
    }
}

/* Convert eSpeak's Unicode character offsets to NSString UTF-16 offsets.
 * The cursor advances monotonically through the source text. */
static NSUInteger
advanceText(NSString *text, NSUInteger index, NSUInteger count)
{
  while (count-- && index < [text length])
    {
      unichar c = [text characterAtIndex: index++];
      if (c >= 0xd800 && c <= 0xdbff && index < [text length]) index++;
    }
  return index;
}

- (void) _output: (GSAVSpeechJob *)job
{
  const short *samples = [job->samples bytes];
  NSUInteger frames = [job->samples length] / sizeof(short);
  const GSAVSpeechWord *words = [job->words bytes];
  NSUInteger count = [job->words length] / sizeof(*words);
  NSUInteger frame = 0, word = 0, character = 0, index = 0;
  NSString *text = [job->utterance speechString];
  AVAudioFormat *format = nil;
#ifdef AVFOUNDATION_HAVE_SDL
  SDL_AudioDeviceID device = 0;
  BOOL initialized = NO;
#endif

  if ([self _speechCancelled]) return;
  if (job->callback)
    format = AUTORELEASE([[AVAudioFormat alloc]
      initStandardFormatWithSampleRate: job->sampleRate channels: 1]);
  else if (frames)
    {
#ifdef AVFOUNDATION_HAVE_SDL
      SDL_AudioSpec spec;
      SDL_zero(spec);
      spec.freq = job->sampleRate;
      spec.channels = 1;
      spec.format = AUDIO_S16SYS;
      spec.samples = 256;
      initialized = SDL_InitSubSystem(SDL_INIT_AUDIO) == 0;
      if (initialized) device = SDL_OpenAudioDevice(NULL, 0, &spec, NULL, 0);
      if ([job->samples length] > UINT32_MAX)
        {
          [self _fail: @"Speech exceeds the SDL audio queue size limit"];
          goto cleanup;
        }
      if (!device ||
          SDL_QueueAudio(device, samples, [job->samples length]) != 0)
        {
          [self _fail: [NSString stringWithUTF8String: SDL_GetError()]];
          goto cleanup;
        }
      SDL_PauseAudioDevice(device, 0);
#else
      [self _fail: @"Speech playback requires SDL2"];
      return;
#endif
    }

  while (![self _speechCancelled])
    {
      BOOL atWord = word < count && words[word].frame <= frame;
      if ((atWord && word > 0) || frame == frames) [self _boundary];
      if ([self isPaused])
        {
#ifdef AVFOUNDATION_HAVE_SDL
          if (device) SDL_PauseAudioDevice(device, 1);
#endif
          if (![self _delay: 0]) break;
#ifdef AVFOUNDATION_HAVE_SDL
          if (device) SDL_PauseAudioDevice(device, 0);
#endif
        }
      if ([self _speechCancelled]) break;
      if (atWord)
        {
          NSRange r = words[word++].range;
          if (r.location < character) index = character = 0;
          index = advanceText(text, index, r.location - character);
          character = r.location;
          r = NSMakeRange(index, advanceText(text, index, r.length) - index);
          if (r.length)
            @synchronized(self)
              {
                [self _notify: @selector(speechSynthesizer:willSpeakRangeOfSpeechString:utterance:)
                        range: [NSValue valueWithRange: r]];
              }
          continue;
        }
      if (job->callback)
        {
          NSUInteger length = MIN(1024, frames - frame), i;
          AVAudioPCMBuffer *buffer;
          if (word < count) length = MIN(length, words[word].frame - frame);
          buffer = [[AVAudioPCMBuffer alloc] initWithPCMFormat: format
            frameCapacity: length];
          if (!buffer) { [self _fail: @"Speech buffer allocation failed"]; break; }
          [buffer setFrameLength: length];
          for (i = 0; i < length; i++)
            [buffer floatChannelData][0][i] = samples[frame + i] / 32768.0f;
          CALL_NON_NULL_BLOCK(job->callback, buffer);
          RELEASE(buffer);
          frame += length;
          if (!length) break;
        }
      else if (frame == frames) break;
#ifdef AVFOUNDATION_HAVE_SDL
      if (device)
        {
          [NSThread sleepForTimeInterval: 0.005];
          frame = frames - SDL_GetQueuedAudioSize(device) / sizeof(short);
        }
#endif
    }
#ifdef AVFOUNDATION_HAVE_SDL
cleanup:
  if (device) SDL_CloseAudioDevice(device);
  if (initialized) SDL_QuitSubSystem(SDL_INIT_AUDIO);
#endif
}

- (void) _runSpeech: (id)unused
{
  BOOL more;
  do
    {
      CREATE_AUTORELEASE_POOL(pool);
      GSAVSpeechJob *job;
      @synchronized(self)
        {
          job = RETAIN([_queue firstObject]);
          DESTROY(_error);
          if (!_cancelled) Notify(didStartSpeechUtterance);
        }
      job->samples = [[NSMutableData alloc] init];
      job->words = [[NSMutableData alloc] init];
      if ([self _delay: [job->utterance preUtteranceDelay]])
        {
          if (GSAVRenderSpeech(job))
            {
              [self _output: job];
              if (![self error]) [self _delay: [job->utterance postUtteranceDelay]];
            }
          else if (![self _speechCancelled])
            [self _fail: @"Speech synthesis failed. Check eSpeak NG and its voice data."];
        }
      @synchronized(self)
        {
          if (_cancelled || _error) Notify(didCancelSpeechUtterance);
          else Notify(didFinishSpeechUtterance);
          [_queue removeObjectAtIndex: 0];
          _paused = _pauseAtWord = _stopAtWord = _cancelled = NO;
          more = [_queue count] > 0;
        }
      RELEASE(job);
      RELEASE(pool);
    }
  while (more);
}
@end
