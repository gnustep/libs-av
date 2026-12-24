/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVSampleBufferAudioRenderer_h_GNUSTEP_INCLUDE
#define _AVSampleBufferAudioRenderer_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)
@class GSAVSampleBuffer;

@interface AVSampleBufferAudioRenderer : NSObject
{
  unsigned int _device;
  int _rate, _channels;
  BOOL _paused;
  NSError *_error;
}
@property (nonatomic, readonly) NSError *error;

- (BOOL) enqueueSampleBuffer: (GSAVSampleBuffer *)sample;

- (void) setPaused: (BOOL)paused;

- (BOOL) isReadyForMoreMediaData;

- (void) flush;
@end
#endif
#endif
