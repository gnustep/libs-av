/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVCameraCalibrationData_h_GNUSTEP_INCLUDE
#define _AVCameraCalibrationData_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVCameraCalibrationData : NSObject
{
  NSSize _intrinsicMatrixReferenceDimensions;
  float _pixelSize;
  NSPoint _principalPoint;
  double _focalLength;
}
@property (nonatomic, readonly) NSSize intrinsicMatrixReferenceDimensions;
@property (nonatomic, readonly) float pixelSize;
@property (nonatomic, readonly) NSPoint principalPoint;
@property (nonatomic, readonly) double focalLength;

- (id) initWithDimensions: (NSSize)size
             focalLength: (double)focal
          principalPoint: (NSPoint)point
               pixelSize: (float)pixelSize;

- (NSPoint) projectX: (double)x y: (double)y depth: (double)depth;
@end
#endif
#endif
