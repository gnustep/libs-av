/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVCapturePhotoOutput.h>
#import <AVFoundation/AVCapturePhoto.h>
#import <AVFoundation/AVCapturePhotoSettings.h>
#import <AVFoundation/GSAVSampleBuffer.h>
#import "GSAVMediaBackendPrivate.h"

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVCapturePhotoOutput
@synthesize latestFrame = _latestFrame;

- (BOOL) appendSampleBuffer: (GSAVSampleBuffer *)sample
{
  if (![[sample formatName] isEqual: @"rgb24"] || [sample isCompressed])
    return NO;
  ASSIGN(_latestFrame, sample);
  return YES;
}

- (AVCapturePhoto *) photoWithSettings: (AVCapturePhotoSettings *)settings
{
  return AUTORELEASE([[AVCapturePhoto alloc] initWithSampleBuffer: _latestFrame
                                                         settings: settings]);
}

- (void) capturePhotoWithSettings: (AVCapturePhotoSettings *)settings
                        delegate: (id)delegate
{
  AVCapturePhoto *photo = [self photoWithSettings: settings];
  NSError *error = photo ? nil : GSAVMediaError(@"No RGB frame available", 0);
  if ([delegate respondsToSelector: @selector(captureOutput:didFinishProcessingPhoto:error:)])
    [delegate captureOutput: self didFinishProcessingPhoto: photo error: error];
}

- (void) dealloc
{
  RELEASE(_latestFrame);
  DEALLOC
}

@end
#endif
