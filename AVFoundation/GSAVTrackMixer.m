/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVAssetReaderAudioMixOutput.h>
#import <AVFoundation/AVAssetReaderVideoCompositionOutput.h>
#import <AVFoundation/AVAudioMix.h>
#import <AVFoundation/AVAudioMixInputParameters.h>
#import <AVFoundation/AVVideoComposition.h>
#import <AVFoundation/AVVideoCompositionInstruction.h>
#import <AVFoundation/AVVideoCompositionLayerInstruction.h>
#import <AVFoundation/AVVideoCompositionCoreAnimationTool.h>
#include <math.h>
#import "GSAVTrackMixer.h"
@implementation GSAVTrackMixer

- (id) initWithOutput: (AVAssetReaderTrackOutput *)output
              tracks: (NSArray *)tracks
                 URL: (NSURL *)url
               range: (CMTimeRange)range
               error: (NSError **)error
{
  if (!(self = [super init]))
    return nil;
  ASSIGNCOPY(_tracks, tracks);
  _decoders = [NSMutableArray new];
  _samples = [NSMutableArray new];
  _cursor = CMTimeGetSeconds(range.start);
  NSMutableDictionary *settings =
    [NSMutableDictionary dictionaryWithDictionary: [output outputSettings]];
  _audio = [output isKindOfClass: [AVAssetReaderAudioMixOutput class]];
  if (_audio)
    {
      ASSIGN(_mix, [(AVAssetReaderAudioMixOutput *)output audioMix]);
      if ([tracks count] > 1)
        {
          if (![settings objectForKey: AVSampleRateKey])
            [settings setObject: @48000 forKey: AVSampleRateKey];
          if (![settings objectForKey: AVNumberOfChannelsKey])
            [settings setObject: @2 forKey: AVNumberOfChannelsKey];
        }
    }
  else
    {
      ASSIGN(_composition,
             [(AVAssetReaderVideoCompositionOutput *)output videoComposition]);
      if (_composition)
        {
          NSSize size = [_composition renderSize];
          if (size.width > 0 && size.height > 0)
            {
              [settings setObject: [NSNumber numberWithDouble: size.width]
                           forKey: AVVideoWidthKey];
              [settings setObject: [NSNumber numberWithDouble: size.height]
                           forKey: AVVideoHeightKey];
            }
        }
      if ([settings objectForKey: GSAVPixelFormatKey]
          && ![[settings objectForKey: GSAVPixelFormatKey] isEqual: @"rgb24"])
        {
          *error = GSAVMediaError(@"Composition requires RGB24", 0);
          RELEASE(self);
          return nil;
        }
    }
  for (AVAssetTrack *track in tracks)
    {
      GSAVDecoder *decoder = [[GSAVDecoder alloc] initWithURL: url
                                                  streamIndex: [track trackID] - 1
                                                     settings: settings
                                                    timeRange: range
                                                        error: error];
      if (!decoder)
        {
          RELEASE(self);
          return nil;
        }
      [_decoders addObject: decoder];
      RELEASE(decoder);
      [_samples addObject: [NSNull null]];
    }
  return self;
}

- (void) dealloc
{
  RELEASE(_mix);
  RELEASE(_composition);
  RELEASE(_tracks);
  RELEASE(_decoders);
  RELEASE(_samples);
  DEALLOC
}

- (GSAVSampleBuffer *) _mixAudio: (CMTime)time
                       duration: (double)duration
                      reference: (GSAVSampleBuffer *)ref
                          error: (NSError **)error
{
  int rate = [ref sampleRate], channels = [ref channelCount];
  NSInteger frames = MAX(1, llround(duration * rate));
  NSMutableData *data =
    [NSMutableData dataWithLength: frames * channels * sizeof(float)];
  float *dest = [data mutableBytes];
  for (NSUInteger i = 0; i < [_tracks count]; i++)
    {
      GSAVSampleBuffer *sample = [_samples objectAtIndex: i];
      if ((id)sample == [NSNull null])
        continue;
      if ([sample sampleRate] != rate || [sample channelCount] != channels)
        {
          *error = GSAVMediaError(@"Mismatched PCM formats", 0);
          return nil;
        }
      NSInteger offset = llround(
        (_cursor - CMTimeGetSeconds([sample presentationTimeStamp])) * rate);
      if (offset < 0)
        continue;
      const float *src = [[sample data] bytes];
      int trackID = [[_tracks objectAtIndex: i] trackID];
      AVAudioMixInputParameters *params = nil;
      for (AVAudioMixInputParameters *p in [_mix inputParameters])
        if ([p trackID] == trackID)
          {
            params = p;
            break;
          }
      for (NSInteger f = 0; f < frames && offset + f < [sample numberOfSamples];
           f++)
        {
          float gain = 1, a, b;
          CMTimeRange r;
          CMTime t = CMTimeMakeWithSeconds(_cursor + (double)f / rate, rate);
          if (params &&
              [params getVolumeRampForTime: t
                               startVolume:&a
                                 endVolume:&b
                                 timeRange:&r])
            {
              gain = a;
              if (CMTimeGetSeconds(r.duration) > 0)
                gain += (b - a)
                        * (CMTimeGetSeconds(t) - CMTimeGetSeconds(r.start))
                        / CMTimeGetSeconds(r.duration);
            }
          for (int c = 0; c < channels; c++)
            dest[f * channels + c] += src[(offset + f) * channels + c] * gain;
        }
    }
  return RETAIN([GSAVSampleBuffer sampleBufferWithFloatAudioData: data
                                                      sampleRate: rate
                                                        channels: channels
                                                presentationTime: time]);
}

- (GSAVSampleBuffer *) _compose: (CMTime)time
                      duration: (double)duration
                     reference: (GSAVSampleBuffer *)ref
                         error: (NSError **)error
{
  NSArray *layers = nil;
  for (AVVideoCompositionInstruction *instruction in [_composition instructions])
    {
      CMTimeRange r = [instruction timeRange];
      double elapsed = _cursor - CMTimeGetSeconds(r.start);
      if (elapsed >= 0
          && (!AVTimeIsNumeric(r.duration)
              || elapsed < CMTimeGetSeconds(r.duration)))
        {
          layers = [instruction layerInstructions];
          break;
        }
    }
  GSAVSampleBuffer *frame = [GSAVSampleBuffer
    sampleBufferWithRGB24Data: [NSMutableData
                                dataWithLength: (NSUInteger)[ref width] *
                                               [ref height] * 3]
                        width: [ref width]
                       height: [ref height]
             presentationTime: time
                     duration: CMTimeMakeWithSeconds(duration, 1000000)];
  AVVideoCompositionCoreAnimationTool *tool
    = AUTORELEASE([AVVideoCompositionCoreAnimationTool new]);
  for (id layer in [(layers ?: _tracks) reverseObjectEnumerator])
    {
      for (NSUInteger i = 0; i < [_tracks count]; i++)
        {
          if ([[_tracks objectAtIndex: i] trackID] != [layer trackID])
            continue;
          GSAVSampleBuffer *sample = [_samples objectAtIndex: i];
          if ((id)sample == [NSNull null]
              || CMTimeGetSeconds([sample presentationTimeStamp])
                   > _cursor + 1e-7)
            continue;
          [tool setOverlay: sample];
          [tool setOpacity: layers ? [layer opacityAtTime: time] : 1];
          frame = [tool compositeFrame: frame];
          if (!frame)
            {
              *error
                = GSAVMediaError(@"Set a common render size for video layers", 0);
              return nil;
            }
        }
    }
  return RETAIN(frame);
}

- (GSAVSampleBuffer *) copyNextSampleWithError: (NSError **)error
{
  if (_atEnd) return nil;
  NSError *localError = nil;
  if (!error) error = &localError;
  *error = nil;
  double start = INFINITY, end = INFINITY;
  GSAVSampleBuffer *reference = nil;
  for (NSUInteger i = 0; i < [_decoders count]; i++)
    {
      GSAVDecoder *decoder = [_decoders objectAtIndex: i];
      GSAVSampleBuffer *s = [_samples objectAtIndex: i];
      if ((id)s == [NSNull null])
        s = nil;
      if (!s && ![decoder atEnd])
        {
          s = [decoder copyNextSampleWithError: error];
          if (*error)
            return nil;
          if (s)
            {
              [_samples replaceObjectAtIndex: i withObject: s];
              RELEASE(s);
            }
        }
      if (!s)
        continue;
      double pts = CMTimeGetSeconds([s presentationTimeStamp]);
      if (pts < start)
        {
          start = pts;
          reference = s;
        }
    }
  if (!reference)
    {
      _atEnd = YES;
      return nil;
    }
  _cursor = MAX(start, _cursor);
  for (NSUInteger i = 0; i < [_samples count]; i++)
    {
      GSAVSampleBuffer *s = [_samples objectAtIndex: i];
      if ((id)s == [NSNull null])
        continue;
      double pts = CMTimeGetSeconds([s presentationTimeStamp]);
      double duration = CMTimeGetSeconds([s duration]);
      if (duration <= 0)
        {
          *error
            = GSAVMediaError(@"Cannot combine samples of unknown duration", 0);
          return nil;
        }
      end = MIN(end, pts > _cursor + 1e-7 ? pts : pts + duration);
    }
  if (end <= _cursor)
    {
      *error = GSAVMediaError(@"Non-increasing sample timestamps", 0);
      return nil;
    }
  /* The public CMTimeValue is 32-bit. Preserve sample precision while
     the timestamp fits and reduce the scale for long recordings. */
  int scale = _audio ? [reference sampleRate] : 90000;
  while (scale > 1 && _cursor * scale > INT_MAX) scale /= 2;
  CMTime time = CMTimeMake((int)llround(_cursor * scale), scale);
  NSAutoreleasePool *pool = [NSAutoreleasePool new];
  GSAVSampleBuffer *result = _audio ? [self _mixAudio: time
                                             duration: end - _cursor
                                            reference: reference
                                                error: error]
                                    : [self _compose: time
                                            duration: end - _cursor
                                           reference: reference
                                               error: error];
  for (NSUInteger i = 0; i < [_samples count]; i++)
    {
      GSAVSampleBuffer *s = [_samples objectAtIndex: i];
      if ((id)s == [NSNull null])
        continue;
      if (CMTimeGetSeconds([s presentationTimeStamp])
            + CMTimeGetSeconds([s duration])
          <= end + 1e-7)
        [_samples replaceObjectAtIndex: i withObject: [NSNull null]];
    }
  NSError *failure = RETAIN(*error);
  RELEASE(pool);
  *error = AUTORELEASE(failure);
  if (!result && !*error)
    *error = GSAVMediaError(@"Could not construct a mixed sample", 0);
  _cursor = end;
  return result;
}
@end
