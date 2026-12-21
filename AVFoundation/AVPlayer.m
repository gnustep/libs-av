/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import "AVPlayer.h"

#import "AVPlayerItemVideoOutput.h"
#import "AVAssetReader.h"
#import "AVAssetReaderTrackOutput.h"
#import "AVMediaFormat.h"
#import "AVError.h"
#import "AVAudioTypes.h"
#include <time.h>
#include <math.h>
#ifdef AVFOUNDATION_HAVE_SDL
#include <SDL.h>
#endif

@interface AVPlayerItemVideoOutput (Presentation)
- (void) _presentSample: (GSAVSampleBuffer *)sample atTime: (CMTime)time;
@end

@interface AVPlayer (Playback)
- (void) _updatePlayback;
@end

static double
hostSeconds(void)
{
  struct timespec now;
  clock_gettime(CLOCK_MONOTONIC, &now);
  return now.tv_sec + now.tv_nsec * 1e-9;
}

/* A timer retains its target. Keep the back pointer unretained and
 * invalidate the timer before the owning player releases this session. */
@interface GSAVPlayback : NSObject
{
@public
  AVPlayer *player;
  NSTimer *timer;
  AVAssetReader *reader;
  AVAssetReaderTrackOutput *video, *audio;
  GSAVSampleBuffer *next;
  double duration, origin, anchor;
  float speed;
  BOOL audioEnded;
  uint64_t submitted;
  unsigned int device;
  BOOL initialized;
}
- (void) suspend;
- (void) close;
- (void) resume;
- (NSError *) prepare;
- (NSError *) fillAudio;
- (double) position;
- (void) present: (GSAVSampleBuffer *)sample;
@end

@implementation GSAVPlayback

- (void) suspend
{
  [timer invalidate];
  DESTROY(timer);
#ifdef AVFOUNDATION_HAVE_SDL
  if (device) SDL_PauseAudioDevice(device, 1);
#endif
}

- (void) resume
{
  anchor = hostSeconds() - CMTimeGetSeconds([player currentTime]) / speed;
  timer = RETAIN([NSTimer scheduledTimerWithTimeInterval: 0.01 target: self
    selector: @selector(tick:) userInfo: nil repeats: YES]);
#ifdef AVFOUNDATION_HAVE_SDL
  if (device) SDL_PauseAudioDevice(device, 0);
#endif
}

- (void) tick: (NSTimer *)sender
{
  /* End notifications can synchronously replace the item or player. */
  AVPlayer *owner = RETAIN(player);
  [owner _updatePlayback];
  RELEASE(owner);
}

- (void) close
{
  /* The timer may still retain this session during an end notification.
   * Release the device before the next item attempts to open it. */
  [self suspend];
  [reader cancelReading];
#ifdef AVFOUNDATION_HAVE_SDL
  if (device) SDL_CloseAudioDevice(device);
  if (initialized) SDL_QuitSubSystem(SDL_INIT_AUDIO);
  device = 0;
  initialized = NO;
#endif
}

- (void) dealloc
{
  RELEASE(next);
  RELEASE(video);
  RELEASE(audio);
  RELEASE(reader);
  DEALLOC
}

- (void) present: (GSAVSampleBuffer *)sample
{
  AVPlayerItemVideoOutput *output;
  for (output in [[player currentItem] outputs])
    if ([output isKindOfClass: [AVPlayerItemVideoOutput class]])
      [output _presentSample: sample atTime: [player currentTime]];
}

- (NSError *) prepare
{
  AVAsset *asset = [[player currentItem] asset];
  NSError *error = nil;
  AVAssetTrack *track;
  duration = CMTimeGetSeconds([asset duration]);
  origin = CMTimeGetSeconds([player currentTime]);
  reader = [[AVAssetReader alloc] initWithAsset: asset error: &error];
  if (!reader) return error;
  [reader setTimeRange: CMTimeRangeMake([player currentTime], kCMTimeIndefinite)];
  track = [[asset tracksWithMediaType: AVMediaTypeVideo] firstObject];
  if (track)
    {
      video = [[AVAssetReaderTrackOutput alloc] initWithTrack: track
        outputSettings: [NSDictionary dictionary]];
      [reader addOutput: video];
    }
#ifdef AVFOUNDATION_HAVE_SDL
  track = [[asset tracksWithMediaType: AVMediaTypeAudio] firstObject];
  if (track)
    {
      SDL_AudioSpec spec;
      SDL_zero(spec);
      spec.freq = 48000;
      spec.channels = 2;
      spec.format = AUDIO_F32SYS;
      spec.samples = 512;
      initialized = SDL_InitSubSystem(SDL_INIT_AUDIO) == 0;
      if (initialized) device = SDL_OpenAudioDevice(NULL, 0, &spec, NULL, 0);
      if (device)
        {
          NSDictionary *settings = [NSDictionary dictionaryWithObjectsAndKeys:
            [NSNumber numberWithInt: lrint(48000 / speed)], AVSampleRateKey,
            [NSNumber numberWithInt: 2], AVNumberOfChannelsKey, nil];
          audio = [[AVAssetReaderTrackOutput alloc] initWithTrack: track
            outputSettings: settings];
          [reader addOutput: audio];
        }
    }
#endif
  if ((!video && !audio) || duration <= 0)
    return [NSError errorWithDomain: AVFoundationErrorDomain
      code: AVErrorOperationNotSupportedForAsset userInfo:
      [NSDictionary dictionaryWithObject:
        @"Playback requires a finite video track or an available audio output."
        forKey: NSLocalizedDescriptionKey]];
  if (![reader startReading]) return [reader error];
  next = [video copyNextSampleBuffer];
  [self present: next];
  return [self fillAudio];
}

- (NSError *) fillAudio
{
#ifdef AVFOUNDATION_HAVE_SDL
  while (device && !audioEnded && SDL_GetQueuedAudioSize(device) < 96000)
    {
      GSAVSampleBuffer *sample = [audio copyNextSampleBuffer];
      NSData *pcm;
      int result;
      if (!sample) { audioEnded = YES; break; }
      pcm = [sample data];
      result = SDL_QueueAudio(device, [pcm bytes], [pcm length]);
      submitted += [pcm length];
      RELEASE(sample);
      if (result)
        return [NSError errorWithDomain: AVFoundationErrorDomain code: AVErrorUnknown
          userInfo: [NSDictionary dictionaryWithObject:
            [NSString stringWithUTF8String: SDL_GetError()]
            forKey: NSLocalizedDescriptionKey]];
    }
#endif
  return [reader error];
}

- (double) position
{
  double now = hostSeconds();
#ifdef AVFOUNDATION_HAVE_SDL
  if (device)
    {
      unsigned int remaining = SDL_GetQueuedAudioSize(device);
      /* Follow consumed stereo float PCM. Keep the host clock aligned
       * for video that continues after the audio track finishes. */
      if (!audioEnded || remaining)
        {
          double seconds = origin + (submitted - remaining) * speed
            / (48000.0 * 2 * sizeof(float));
          anchor = now - seconds / speed;
          return seconds;
        }
    }
#endif
  return (now - anchor) * speed;
}
@end

@implementation AVPlayer

- (id) init
{
  return [self initWithPlayerItem: nil];
}

+ (id) playerWithURL: (NSURL *)URL
{
  return [self playerWithPlayerItem: [AVPlayerItem playerItemWithURL: URL]];
}

+ (id) playerWithPlayerItem: (AVPlayerItem *)item
{
  return AUTORELEASE([[self alloc] initWithPlayerItem: item]);
}

- (id) initWithPlayerItem: (AVPlayerItem *)item
{
  self = [super init];
  if (self != nil)
    {
      _actionAtItemEnd = AVPlayerActionAtItemEndPause;
      _currentTime = kCMTimeZero;
      [self replaceCurrentItemWithPlayerItem: item];
    }
  return self;
}

- (void) dealloc
{
  [_playback close];
  RELEASE(_playback);
  RELEASE(_error);
  RELEASE(_currentItem);
  [super dealloc];
}

- (void) replaceCurrentItemWithPlayerItem: (AVPlayerItem *)item
{
  [_playback close];
  [_playback present: nil];
  DESTROY(_playback);
  DESTROY(_error);
  _currentTime = kCMTimeZero;
  ASSIGN(_currentItem, item);
  _rate = 0.0;
  if (_currentItem == nil)
    {
      _status = AVPlayerStatusUnknown;
    }
  else if ([_currentItem status] == AVPlayerItemStatusReadyToPlay)
    {
      _status = AVPlayerStatusReadyToPlay;
    }
  else
    {
      _status = AVPlayerStatusFailed;
    }
}

- (AVPlayerItem *) currentItem
{
  return _currentItem;
}

- (AVPlayerStatus) status
{
  return _status;
}

- (float) rate
{
  return _rate;
}

- (NSError *) error
{
  return _error ? _error : [_currentItem error];
}

- (BOOL) hasAudioOutput
{
  return _playback && _playback->device != 0;
}

- (void) _failed: (NSError *)error
{
  ASSIGN(_error, error);
  _status = AVPlayerStatusFailed;
  _rate = 0;
  [_playback close];
  DESTROY(_playback);
}

- (void) _prepareAtRate: (float)speed
{
  NSError *error;
  [_playback close];
  DESTROY(_playback);
  _playback = [GSAVPlayback new];
  _playback->player = self;
  _playback->speed = speed;
  error = [_playback prepare];
  if (error) [self _failed: error];
}

- (void) setRate: (float)rate
{
  if (_status != AVPlayerStatusReadyToPlay || rate == _rate) return;
  [self pause];
  if (!isfinite(rate) || rate <= 0) return;
  _rate = MIN(4, MAX(0.25f, rate));
  if (!_playback || _playback->speed != _rate)
    [self _prepareAtRate: _rate];
  [_playback resume];
}

- (void) play
{
  [self setRate: 1.0];
}

- (void) pause
{
  [_playback suspend];
  _rate = 0;
}

- (CMTime) currentTime
{
  return _currentTime;
}

- (void) seekToTime: (CMTime)time
{
  double duration;
  if (_status != AVPlayerStatusReadyToPlay || !AVTimeIsNumeric(time)) return;
  duration = CMTimeGetSeconds([_currentItem duration]);
  _currentTime = CMTimeMakeWithSeconds(
    MAX(0, MIN(duration, CMTimeGetSeconds(time))), 1000);
  [self _prepareAtRate: _rate > 0 ? _rate : 1];
  if (_rate > 0) [_playback resume];
}

- (void) _updatePlayback
{
  NSError *error = [_playback fillAudio];
  double position = [_playback position];
  double duration = _playback->duration;
  _currentTime = CMTimeMakeWithSeconds(MIN(position, duration), 1000);
  while (_playback->next &&
         CMTimeGetSeconds([_playback->next presentationTimeStamp]) <= position)
    {
      [_playback present: _playback->next];
      DESTROY(_playback->next);
      _playback->next = [_playback->video copyNextSampleBuffer];
    }
  if (!error) error = [_playback->reader error];
  if (error) [self _failed: error];
  else if (position >= duration)
    {
      AVPlayerItem *ended = RETAIN(_currentItem);
      _currentTime = [ended duration];
      [_playback close];
      DESTROY(_playback);
      /* AVQueuePlayer reads the outgoing rate when advancing. */
      if (_actionAtItemEnd != AVPlayerActionAtItemEndAdvance) _rate = 0;
      [[NSNotificationCenter defaultCenter]
        postNotificationName: AVPlayerItemDidPlayToEndTimeNotification
                      object: ended];
      if (_currentItem == ended && !_playback) _rate = 0;
      RELEASE(ended);
    }
}

- (AVPlayerActionAtItemEnd) actionAtItemEnd
{
  return _actionAtItemEnd;
}

- (void) setActionAtItemEnd: (AVPlayerActionAtItemEnd)action
{
  _actionAtItemEnd = action;
}

@end
