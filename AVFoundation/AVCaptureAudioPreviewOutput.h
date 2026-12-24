/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVCaptureAudioPreviewOutput_h_GNUSTEP_INCLUDE
#define _AVCaptureAudioPreviewOutput_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>
#import <AVFoundation/AVCaptureOutput.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)
@class AVSampleBufferAudioRenderer;
@class GSAVSampleBuffer;

@interface AVCaptureAudioPreviewOutput : AVCaptureOutput
{
  float _volume;
  AVSampleBufferAudioRenderer *_renderer;
}
@property (nonatomic, assign) float volume;
@property (nonatomic, readonly) AVSampleBufferAudioRenderer *renderer;

- (id) init;

- (BOOL) appendSampleBuffer: (GSAVSampleBuffer *)sample;
@end
#endif
#endif
