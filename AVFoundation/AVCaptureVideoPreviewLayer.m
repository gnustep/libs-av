/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVCaptureVideoPreviewLayer.h>
#import <AVFoundation/AVCaptureSession.h>
#import <AVFoundation/GSAVSampleBuffer.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVCaptureVideoPreviewLayer
@synthesize session = _session;

+ (id) layerWithSession: (AVCaptureSession *)session
{
  AVCaptureVideoPreviewLayer *layer = AUTORELEASE([self new]);
  [layer setSession: session];
  return layer;
}

- (GSAVSampleBuffer *) currentFrame
{
  return [_session latestVideoFrame];
}

- (void) dealloc
{
  RELEASE(_session);
  DEALLOC
}

@end
#endif
