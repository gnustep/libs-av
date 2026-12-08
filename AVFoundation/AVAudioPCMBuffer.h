/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVAudioPCMBuffer_h_GNUSTEP_INCLUDE
#define _AVAudioPCMBuffer_h_GNUSTEP_INCLUDE

#import <Foundation/NSObject.h>
#import <AVFoundation/AVAudioFormat.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVAudioPCMBuffer : NSObject
{
  AVAudioFormat *_format;
  AVAudioFrameCount _frameCapacity;
  AVAudioFrameCount _frameLength;
  float **_floatChannelData;
}

/**
 * Allocates separate floating-point channel buffers for <var>format</var>
 * with space for <var>frameCapacity</var> frames. Returns nil if allocation
 * fails.
 */
- (id) initWithPCMFormat: (AVAudioFormat *)format
           frameCapacity: (AVAudioFrameCount)frameCapacity;

/**
 * Returns the receiver's format description.
 */
- (AVAudioFormat *) format;

/**
 * Returns the maximum number of audio frames the buffer can hold.
 */
- (AVAudioFrameCount) frameCapacity;

/**
 * Returns the number of valid audio frames currently in the buffer.
 */
- (AVAudioFrameCount) frameLength;

/**
 * Sets the valid frame count to <var>frameLength</var>, clamped to the
 * buffer's capacity.
 */
- (void) setFrameLength: (AVAudioFrameCount)frameLength;

/**
 * Returns buffer-owned pointers to separate floating-point channel arrays.
 * The pointers remain valid only while the buffer exists.
 */
- (float **) floatChannelData;

@end

#endif

#endif
