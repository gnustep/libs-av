/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVCapturePhotoSettings_h_GNUSTEP_INCLUDE
#define _AVCapturePhotoSettings_h_GNUSTEP_INCLUDE

#import <Foundation/NSObject.h>
#import <Foundation/NSDictionary.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVCapturePhotoSettings : NSObject
{
  NSDictionary * _format;
  NSDictionary * _previewPhotoFormat;
  NSDictionary * _metadata;
  NSInteger _flashMode;
  BOOL _highResolutionPhotoEnabled;
  BOOL _autoStillImageStabilizationEnabled;
}

+ (id) photoSettings;
+ (id) photoSettingsWithFormat: (NSDictionary *)format;
+ (id) photoSettingsFromPhotoSettings: (AVCapturePhotoSettings *)settings;
- (NSDictionary *) format;
- (void) setFormat: (NSDictionary *)value;
- (NSDictionary *) previewPhotoFormat;
- (void) setPreviewPhotoFormat: (NSDictionary *)value;
- (NSDictionary *) metadata;
- (void) setMetadata: (NSDictionary *)value;
- (NSInteger) flashMode;
- (void) setFlashMode: (NSInteger)value;
- (BOOL) highResolutionPhotoEnabled;
- (void) setHighResolutionPhotoEnabled: (BOOL)value;
- (BOOL) autoStillImageStabilizationEnabled;
- (void) setAutoStillImageStabilizationEnabled: (BOOL)value;

@end

#endif

#endif
