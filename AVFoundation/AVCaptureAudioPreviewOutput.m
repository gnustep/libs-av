/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVCaptureAudioPreviewOutput.h>
#import <AVFoundation/AVSampleBufferAudioRenderer.h>
#import <AVFoundation/GSAVSampleBuffer.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVCaptureAudioPreviewOutput
@synthesize volume = _volume;
@synthesize renderer = _renderer;

- (id) init
{
  if ((self = [super init]))
    {
      _volume = 1;
      _renderer = [AVSampleBufferAudioRenderer new];
    }
  return self;
}

- (BOOL) appendSampleBuffer: (GSAVSampleBuffer *)sample
{
  if ([sample isCompressed] || ![sample sampleRate])
    return NO;
  NSMutableData *pcm = [NSMutableData dataWithData: [sample data]];
  float *p = [pcm mutableBytes];
  for (NSUInteger i = 0; i < [pcm length] / sizeof(float); i++)
    p[i] *= _volume;
  return [_renderer
    enqueueSampleBuffer:
      [GSAVSampleBuffer
        sampleBufferWithFloatAudioData: pcm
                            sampleRate: [sample sampleRate]
                              channels: [sample channelCount]
                      presentationTime: [sample presentationTimeStamp]]];
}

- (void) dealloc
{
  RELEASE(_renderer);
  DEALLOC
}

@end
#endif
