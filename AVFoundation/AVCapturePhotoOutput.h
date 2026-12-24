/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVCapturePhotoOutput_h_GNUSTEP_INCLUDE
#define _AVCapturePhotoOutput_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>
#import <AVFoundation/AVCaptureOutput.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)
@class AVCapturePhoto;
@class AVCapturePhotoSettings;
@class GSAVSampleBuffer;
@class AVCapturePhotoOutput;
@protocol AVCapturePhotoCaptureDelegate

- (void) captureOutput: (AVCapturePhotoOutput *)output
  didFinishProcessingPhoto: (AVCapturePhoto *)photo
                     error: (NSError *)error;
@end

@interface AVCapturePhotoOutput : AVCaptureOutput
{
  GSAVSampleBuffer *_latestFrame;
}
@property (nonatomic, readonly) GSAVSampleBuffer *latestFrame;

- (BOOL) appendSampleBuffer: (GSAVSampleBuffer *)sample;

- (AVCapturePhoto *) photoWithSettings: (AVCapturePhotoSettings *)settings;

- (void) capturePhotoWithSettings: (AVCapturePhotoSettings *)settings
                        delegate: (id)delegate;
@end
#endif
#endif
