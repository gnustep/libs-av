/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVCaptureVideoDataOutput.h>
#import <Foundation/Foundation.h>
#import "GSAVSampleBuffer.h"
#import "AVMediaFormat.h"

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVCaptureVideoDataOutput

- (NSDictionary *) videoSettings
{
  return _videoSettings;
}

- (void) setVideoSettings: (NSDictionary *)value
{
  ASSIGNCOPY(_videoSettings, value);
}

- (GSAVSampleBuffer *) latestSampleBuffer
{
  return _latestSampleBuffer;
}

- (BOOL) appendSampleBuffer: (GSAVSampleBuffer *)sample
{
  if (![[sample mediaType] isEqual: AVMediaTypeVideo]) return NO;
  ASSIGN(_latestSampleBuffer, sample);
  return YES;
}

- (void) dealloc
{
  RELEASE(_latestSampleBuffer);
  RELEASE(_videoSettings);
  DEALLOC
}

@end

#endif
