/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVCameraCalibrationData.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVCameraCalibrationData
@synthesize intrinsicMatrixReferenceDimensions
  = _intrinsicMatrixReferenceDimensions;
@synthesize pixelSize = _pixelSize;
@synthesize principalPoint = _principalPoint;
@synthesize focalLength = _focalLength;

- (id) initWithDimensions: (NSSize)size
             focalLength: (double)focal
          principalPoint: (NSPoint)point
               pixelSize: (float)pixelSize
{
  if ((self = [super init]))
    {
      if (!(focal > 0 && pixelSize > 0 && size.width > 0 && size.height > 0))
        {
          RELEASE(self);
          return nil;
        }
      _intrinsicMatrixReferenceDimensions = size;
      _principalPoint = point;
      _pixelSize = pixelSize;
      _focalLength = focal;
    }
  return self;
}

- (NSPoint) projectX: (double)x y: (double)y depth: (double)depth
{
  if (!(depth > 0))
    return NSMakePoint(NAN, NAN);
  return NSMakePoint(_principalPoint.x + x * _focalLength / depth,
                     _principalPoint.y + y * _focalLength / depth);
}

@end
#endif
