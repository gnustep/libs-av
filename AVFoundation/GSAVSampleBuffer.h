/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _GSAVSampleBuffer_h_GNUSTEP_INCLUDE
#define _GSAVSampleBuffer_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>
#import <AVFoundation/AVTime.h>

/* A GNUstep-owned media sample, not a CoreMedia/CVPixelBuffer ABI substitute.
 * copyNextSampleBuffer returns a retained object. data returns an independent
 * packed copy: RGB24/BGRA pixels, interleaved float audio, or encoded bytes.
 */
@interface GSAVSampleBuffer : NSObject <NSCopying>
{
@private
  void *_storage;
  NSString *_mediaType;
  CMTime _presentationTime;
  CMTime _duration;
}

/**
 * Returns an autoreleased video sample copied from packed RGB24
 * <var>data</var> with <var>width</var> and <var>height</var> pixels,
 * presentation <var>time</var>, and <var>duration</var>. Returns nil for
 * invalid data or allocation failure.
 */
+ (id) sampleBufferWithRGB24Data: (NSData *)data width: (int)width
                        height: (int)height
              presentationTime: (CMTime)time duration: (CMTime)duration;

/**
 * Returns an autoreleased audio sample copied from interleaved float
 * <var>data</var> at <var>sampleRate</var> hertz with <var>channels</var>
 * channels and presentation <var>time</var>. Returns nil for invalid data
 * or allocation failure.
 */
+ (id) sampleBufferWithFloatAudioData: (NSData *)data sampleRate: (int)sampleRate
                           channels: (int)channels
                   presentationTime: (CMTime)time;

/**
 * Returns the media type identifier, such as AVMediaTypeAudio.
 */
- (NSString *) mediaType;

/**
 * Returns YES if the sample contains encoded media rather than decoded
 * pixels or PCM audio.
 */
- (BOOL) isCompressed;

/** Container packet offset, or -1 if the demuxer did not supply one. */
- (int64_t) sampleReferenceByteOffset;

/**
 * Returns the sample's presentation timestamp.
 */
- (CMTime) presentationTimeStamp;

/**
 * Returns the duration as a CMTime value.
 */
- (CMTime) duration;

/**
 * Returns an independent packed copy of the sample bytes: RGB24 or BGRA
 * pixels, interleaved float audio, or encoded packet data.
 */
- (NSData *) data;

/**
 * Returns the sample format or codec name.
 */
- (NSString *) formatName;

/**
 * Returns the video sample width in pixels, or zero for nonvideo samples.
 */
- (int) width;

/**
 * Returns the video sample height in pixels, or zero for nonvideo samples.
 */
- (int) height;

/**
 * Returns the audio sample rate in hertz, or zero for nonaudio samples.
 */
- (int) sampleRate;

/**
 * Returns the number of audio channels, or zero for nonaudio samples.
 */
- (int) channelCount;

/**
 * Returns one for video samples, the frame count for decoded audio, or zero
 * for other samples and unavailable storage.
 */
- (NSInteger) numberOfSamples;

@end

#endif
