/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVAudioPlayer_h_GNUSTEP_INCLUDE
#define _AVAudioPlayer_h_GNUSTEP_INCLUDE

#import <Foundation/NSObject.h>
#import <Foundation/NSURL.h>
#import <Foundation/NSData.h>
#import <Foundation/NSError.h>
#import <Foundation/NSDate.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVAudioPlayer : NSObject
{
  NSURL *_url;
  NSData *_data;
  NSError *_error;
  NSData *_pcm;
  void *_playback;
  unsigned int _device;
  BOOL _audioInitialized;
  float _volume;
  int _numberOfLoops;

}

/**
 * Initializes the player by synchronously decoding local audio at
 * <var>url</var> into memory. Returns nil on failure and supplies
 * <var>outError</var> when non-NULL.
 */
- (id) initWithContentsOfURL: (NSURL *)url error: (NSError **)outError;

/**
 * Initializes the player by synchronously decoding <var>data</var> into
 * memory. Returns nil on failure and supplies <var>outError</var> when non-
 * NULL.
 */
- (id) initWithData: (NSData *)data error: (NSError **)outError;

/**
 * Prepares the playback resources, returning YES on success or NO on
 * failure. Inspect -error for failure details.
 */
- (BOOL) prepareToPlay;

/**
 * Starts or resumes audio playback, preparing the device if needed. Returns
 * YES on success or NO on failure; inspect -error for details.
 */
- (BOOL) play;

/**
 * Pauses playback while preserving the current position.
 */
- (void) pause;

/**
 * Stops playback and releases the audio device, preserving the current
 * position. Use -setCurrentTime: with zero to restart from the beginning.
 */
- (void) stop;

/**
 * Returns YES while playback is active.
 */
- (BOOL) isPlaying;

/**
 * Returns the audio duration in seconds.
 */
- (NSTimeInterval) duration;

/**
 * Returns the current playback position in seconds.
 */
- (NSTimeInterval) currentTime;

/**
 * Seeks to <var>time</var> seconds, clamped to the audio duration.
 */
- (void) setCurrentTime: (NSTimeInterval)time;

/**
 * GNUstep extension: returns the most recent preparation or playback error,
 * or nil when no error is recorded.
 */
- (NSError *) error;

/**
 * Returns the source URL, or nil when initialized from data.
 */
- (NSURL *) url;

/**
 * Returns the original encoded audio data, or nil when initialized from a
 * URL.
 */
- (NSData *) data;

/**
 * Returns the playback volume, where 0.0 is silent and 1.0 is full volume.
 */
- (float) volume;

/**
 * Sets <var>volume</var>, clamped to the range 0.0 (silent) to 1.0 (full
 * volume).
 */
- (void) setVolume: (float)volume;

/**
 * Returns the number of additional plays; zero plays once and a negative
 * value loops indefinitely.
 */
- (int) numberOfLoops;

/**
 * Sets the number of additional plays to <var>loops</var>; zero plays once
 * and a negative value loops indefinitely.
 */
- (void) setNumberOfLoops: (int)loops;

@end

#endif

#endif
