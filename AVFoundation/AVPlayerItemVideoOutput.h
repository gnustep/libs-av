/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVPlayerItemVideoOutput_h_GNUSTEP_INCLUDE
#define _AVPlayerItemVideoOutput_h_GNUSTEP_INCLUDE

#import <AVFoundation/AVPlayerItemOutput.h>
#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

#import <AVFoundation/GSAVSampleBuffer.h>

@interface AVPlayerItemVideoOutput : AVPlayerItemOutput
{
  GSAVSampleBuffer *_sample;
  BOOL _fresh;
  CMTime _availableFrom;
}

/** Only the default RGB24 format (nil or empty attributes) is supported. */
- (id) initWithPixelBufferAttributes: (NSDictionary *)attributes;
- (BOOL) hasNewPixelBufferForItemTime: (CMTime)time;
/** GNUstep equivalent of copying a pixel buffer. Returns a retained RGB
 * sample for the current presentation, or nil before a frame is available. */
- (GSAVSampleBuffer *) copySampleBufferForItemTime: (CMTime)time
                               itemTimeForDisplay: (CMTime *)displayTime;
@end
#endif
#endif
