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

+ (id) sampleBufferWithRGB24Data: (NSData *)data width: (int)width
                        height: (int)height
              presentationTime: (CMTime)time duration: (CMTime)duration;
+ (id) sampleBufferWithFloatAudioData: (NSData *)data sampleRate: (int)sampleRate
                           channels: (int)channels
                   presentationTime: (CMTime)time;
- (NSString *) mediaType;
- (BOOL) isCompressed;
- (CMTime) presentationTimeStamp;
- (CMTime) duration;
- (NSData *) data;
- (NSString *) formatName;
- (int) width;
- (int) height;
- (int) sampleRate;
- (int) channelCount;
- (NSInteger) numberOfSamples;

@end

#endif
