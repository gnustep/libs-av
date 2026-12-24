/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVCaptureAudioDataOutput_h_GNUSTEP_INCLUDE
#define _AVCaptureAudioDataOutput_h_GNUSTEP_INCLUDE

#import <AVFoundation/AVCaptureOutput.h>
#import <Foundation/NSDictionary.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@class GSAVSampleBuffer;
@interface AVCaptureAudioDataOutput : AVCaptureOutput
{
  GSAVSampleBuffer *_latestSampleBuffer;
  NSDictionary * _audioSettings;
}

/**
 * Returns the audio output settings dictionary.
 */
- (NSDictionary *) audioSettings;

/**
 * Sets the audio output settings dictionary to <var>value</var>.
 */
- (void) setAudioSettings: (NSDictionary *)value;

/** Latest native sample delivered by the capture session. */
- (GSAVSampleBuffer *) latestSampleBuffer;

@end

#endif

#endif
