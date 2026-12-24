/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVMIDIPlayer_h_GNUSTEP_INCLUDE
#define _AVMIDIPlayer_h_GNUSTEP_INCLUDE

#import <Foundation/NSObject.h>
#import <Foundation/NSURL.h>
#import <Foundation/NSData.h>
#import <Foundation/NSDate.h>
#import <Foundation/NSError.h>

@class NSCondition;
@class NSThread;

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

typedef id AVMIDIPlayerCompletionHandler;

@interface AVMIDIPlayer : NSObject
{
  NSURL *_url;
  NSData *_data;
  NSURL *_soundBankURL;
  NSError *_error;
  void *_settings;
  void *_synth;
  void *_audioDriver;
  void *_player;
  AVMIDIPlayerCompletionHandler _completionHandler;
  NSTimeInterval _duration;
  NSTimeInterval _currentPosition;
  /* Legacy playback thread fields retained for binary compatibility. */
  NSCondition *_playbackCondition;
  NSThread *_playbackThread;
  float _rate;
  BOOL _prepared;
  BOOL _playing;
  BOOL _playbackThreadRunning;
  BOOL _stopRequested;
}

/**
 * Initializes and prepares a MIDI synthesizer with <var>inURL</var> and
 * SoundFont <var>bankURL</var>. A nil bank URL searches for a default
 * SoundFont. Returns nil and supplies <var>outError</var> when non-NULL on
 * preparation failure. Audio device creation is deferred until playback.
 */
- (id) initWithContentsOfURL: (NSURL *)inURL
                soundBankURL: (NSURL *)bankURL
                       error: (NSError **)outError;

/**
 * Initializes and prepares a MIDI synthesizer with <var>data</var> and
 * SoundFont <var>bankURL</var>. A nil bank URL searches for a default
 * SoundFont. Returns nil and supplies <var>outError</var> when non-NULL on
 * preparation failure. Audio device creation is deferred until playback.
 */
- (id) initWithData: (NSData *)data
       soundBankURL: (NSURL *)bankURL
              error: (NSError **)outError;

/**
 * Prepares the playback resources, returning YES on success or NO on
 * failure. Inspect -error for failure details.
 */
- (BOOL) prepareToPlay;

/**
 * Starts MIDI playback, preparing resources if needed. Stores
 * <var>completionHandler</var>; this implementation does not invoke the
 * stored handler. Inspect -error if playback fails.
 */
- (void) play: (AVMIDIPlayerCompletionHandler)completionHandler;

/**
 * Stops output at the current position. The next -play: resumes there.
 * Set currentPosition to zero after stopping to rewind.
 */
- (void) stop;

/**
 * Returns YES while playback is active.
 */
- (BOOL) isPlaying;

/**
 * Returns the most recent operation error, or nil if no error is recorded.
 */
- (NSError *) error;

/**
 * Returns the audio duration in seconds.
 */
- (NSTimeInterval) duration;

/**
 * Returns the current MIDI playback position in seconds.
 */
- (NSTimeInterval) currentPosition;

/**
 * Seeks to <var>position</var>, expressed in seconds.
 */
- (void) setCurrentPosition: (NSTimeInterval)position;

/**
 * Returns the playback rate multiplier; 1.0 represents normal speed.
 */
- (float) rate;

/**
 * Sets the playback rate multiplier to <var>rate</var>.
 */
- (void) setRate: (float)rate;

@end

#endif

#endif
