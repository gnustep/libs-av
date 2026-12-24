/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVAudioRecorder_h_GNUSTEP_INCLUDE
#define _AVAudioRecorder_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)
@class AVAudioFile;

@interface AVAudioRecorder : NSObject
{
  unsigned int _device;
  int _rate, _channels;
  long long _frames;
  AVAudioFile *_file;
  NSTimer *_timer;
  NSURL *_url;
  NSDictionary *_settings;
  NSError *_error;
}
@property (nonatomic, readonly) NSURL *url;
@property (nonatomic, readonly) NSDictionary *settings;
@property (nonatomic, readonly) NSError *error;

- (id) initWithURL: (NSURL *)URL
         settings: (NSDictionary *)settings
            error: (NSError **)error;

/** Opens the default SDL capture device and creates or replaces the WAV
 * destination. Record, pause and stop on the same active run loop. */
- (BOOL) prepareToRecord;

- (BOOL) record;

- (BOOL) isRecording;

- (NSTimeInterval) currentTime;

- (void) pause;

- (void) stop;
@end
#endif
#endif
