/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVCapturePhotoSettings.h>
#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVCapturePhotoSettings

- (id) init
{
  self = [super init];
  if (self != nil)
    {
      _metadata = [[NSDictionary alloc] init];
      _flashMode = 0;
      _highResolutionPhotoEnabled = NO;
      _autoStillImageStabilizationEnabled = YES;
    }
  return self;
}

- (NSDictionary *) format
{
  return _format;
}

- (void) setFormat: (NSDictionary *)value
{
  ASSIGNCOPY(_format, value);
}

- (NSDictionary *) previewPhotoFormat
{
  return _previewPhotoFormat;
}

- (void) setPreviewPhotoFormat: (NSDictionary *)value
{
  ASSIGNCOPY(_previewPhotoFormat, value);
}

- (NSDictionary *) metadata
{
  return _metadata;
}

- (void) setMetadata: (NSDictionary *)value
{
  ASSIGNCOPY(_metadata, value);
}

- (NSInteger) flashMode
{
  return _flashMode;
}

- (void) setFlashMode: (NSInteger)value
{
  _flashMode = value;
}

- (BOOL) highResolutionPhotoEnabled
{
  return _highResolutionPhotoEnabled;
}

- (void) setHighResolutionPhotoEnabled: (BOOL)value
{
  _highResolutionPhotoEnabled = value;
}

- (BOOL) autoStillImageStabilizationEnabled
{
  return _autoStillImageStabilizationEnabled;
}

- (void) setAutoStillImageStabilizationEnabled: (BOOL)value
{
  _autoStillImageStabilizationEnabled = value;
}

- (void) dealloc
{
  RELEASE(_format);
  RELEASE(_previewPhotoFormat);
  RELEASE(_metadata);
  DEALLOC
}

+ (id) photoSettings
{
  return AUTORELEASE([[self alloc] init]);
}

+ (id) photoSettingsWithFormat: (NSDictionary *)format
{
  AVCapturePhotoSettings *settings;

  settings = [self photoSettings];
  [settings setFormat: format];
  return settings;
}

+ (id) photoSettingsFromPhotoSettings: (AVCapturePhotoSettings *)source
{
  AVCapturePhotoSettings *settings;

  settings = [self photoSettingsWithFormat: [source format]];
  [settings setPreviewPhotoFormat: [source previewPhotoFormat]];
  [settings setMetadata: [source metadata]];
  [settings setFlashMode: [source flashMode]];
  [settings setHighResolutionPhotoEnabled: [source highResolutionPhotoEnabled]];
  [settings setAutoStillImageStabilizationEnabled:
    [source autoStillImageStabilizationEnabled]];
  return settings;
}

@end

#endif
