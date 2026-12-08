/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVMetadataFaceObject_h_GNUSTEP_INCLUDE
#define _AVMetadataFaceObject_h_GNUSTEP_INCLUDE

#import <AVFoundation/AVMetadataObject.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVMetadataFaceObject : AVMetadataObject
{
  NSInteger _faceID;
  BOOL _hasRollAngle;
  double _rollAngle;
  BOOL _hasYawAngle;
  double _yawAngle;
}

/**
 * Returns the identifier assigned to the detected face.
 */
- (NSInteger) faceID;

/**
 * Returns YES if a roll angle is available for the detected face.
 */
- (BOOL) hasRollAngle;

/**
 * Returns the detected face's roll angle in degrees.
 */
- (double) rollAngle;

/**
 * Returns YES if a yaw angle is available for the detected face.
 */
- (BOOL) hasYawAngle;

/**
 * Returns the detected face's yaw angle in degrees.
 */
- (double) yawAngle;

@end

#endif

#endif
