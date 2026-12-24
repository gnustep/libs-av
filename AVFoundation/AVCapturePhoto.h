/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVCapturePhoto_h_GNUSTEP_INCLUDE
#define _AVCapturePhoto_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>
#import <AVFoundation/AVTime.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)
@class AVCapturePhotoSettings;
@class AVCaptureResolvedPhotoSettings;
@class GSAVSampleBuffer;

@interface AVCapturePhoto : NSObject
{
  GSAVSampleBuffer *_pixelBuffer;
  AVCaptureResolvedPhotoSettings *_resolvedSettings;
}
@property (nonatomic, readonly) GSAVSampleBuffer *pixelBuffer;
@property (nonatomic, readonly) AVCaptureResolvedPhotoSettings *resolvedSettings;

- (id) initWithSampleBuffer: (GSAVSampleBuffer *)sample
                  settings: (AVCapturePhotoSettings *)settings;

- (NSDictionary *) metadata;

- (CMTime) timestamp;

- (NSData *) fileDataRepresentation;
@end
#endif
#endif
