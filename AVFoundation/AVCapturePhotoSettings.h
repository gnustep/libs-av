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

/**
 * Returns autoreleased photo settings with default values.
 */
+ (id) photoSettings;

/**
 * Returns autoreleased photo settings using a copy of <var>format</var>.
 */
+ (id) photoSettingsWithFormat: (NSDictionary *)format;

/**
 * Returns an autoreleased copy of <var>settings</var>.
 */
+ (id) photoSettingsFromPhotoSettings: (AVCapturePhotoSettings *)settings;

/**
 * Returns the receiver's format description.
 */
- (NSDictionary *) format;

/**
 * Sets the photo format dictionary to <var>value</var>.
 */
- (void) setFormat: (NSDictionary *)value;

/**
 * Returns the requested preview photo format dictionary.
 */
- (NSDictionary *) previewPhotoFormat;

/**
 * Sets the preview photo format dictionary to <var>value</var>.
 */
- (void) setPreviewPhotoFormat: (NSDictionary *)value;

/**
 * Returns the metadata dictionary to associate with the photo.
 */
- (NSDictionary *) metadata;

/**
 * Sets the photo metadata dictionary to <var>value</var>.
 */
- (void) setMetadata: (NSDictionary *)value;

/**
 * Returns the configured flash mode.
 */
- (NSInteger) flashMode;

/**
 * Sets the flash mode to <var>value</var>.
 */
- (void) setFlashMode: (NSInteger)value;

/**
 * Returns YES if high resolution photo capture is requested.
 */
- (BOOL) highResolutionPhotoEnabled;

/**
 * Sets the high resolution photo capture preference to <var>value</var>.
 */
- (void) setHighResolutionPhotoEnabled: (BOOL)value;

/**
 * Returns YES if automatic still image stabilization is requested.
 */
- (BOOL) autoStillImageStabilizationEnabled;

/**
 * Sets the automatic still image stabilization preference to
 * <var>value</var>.
 */
- (void) setAutoStillImageStabilizationEnabled: (BOOL)value;

@end

#endif

#endif
