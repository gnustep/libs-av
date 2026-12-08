/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVAudioFormat_h_GNUSTEP_INCLUDE
#define _AVAudioFormat_h_GNUSTEP_INCLUDE

#import <Foundation/NSObject.h>
#import <Foundation/NSDictionary.h>
#import <AVFoundation/AVAudioTypes.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVAudioFormat : NSObject
{
  double _sampleRate;
  AVAudioChannelCount _channelCount;
}

/**
 * Initializes a standard floating-point PCM format with
 * <var>sampleRate</var> in hertz and <var>channels</var> audio channels.
 */
- (id) initStandardFormatWithSampleRate: (double)sampleRate
                               channels: (AVAudioChannelCount)channels;

/**
 * Returns the audio sample rate in hertz.
 */
- (double) sampleRate;

/**
 * Returns the number of audio channels.
 */
- (AVAudioChannelCount) channelCount;

/**
 * Returns the audio format settings dictionary.
 */
- (NSDictionary *) settings;

@end

#endif

#endif
