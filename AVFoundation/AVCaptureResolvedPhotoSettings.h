/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVCaptureResolvedPhotoSettings_h_GNUSTEP_INCLUDE
#define _AVCaptureResolvedPhotoSettings_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)
@class AVCapturePhotoSettings;
@class GSAVSampleBuffer;

@interface AVCaptureResolvedPhotoSettings : NSObject
{
  int64_t _uniqueID;
  NSSize _photoDimensions;
  NSDictionary *_metadata;
}
@property (nonatomic, readonly) int64_t uniqueID;
@property (nonatomic, readonly) NSSize photoDimensions;
@property (nonatomic, readonly) NSDictionary *metadata;

- (id) initWithSettings: (AVCapturePhotoSettings *)settings
          sampleBuffer: (GSAVSampleBuffer *)sample;
@end
#endif
#endif
