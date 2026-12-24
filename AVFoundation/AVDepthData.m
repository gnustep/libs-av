/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVDepthData.h>
#import <AVFoundation/AVCameraCalibrationData.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVDepthData
@synthesize depthDataMap = _depthDataMap;
@synthesize width = _width;
@synthesize height = _height;
@synthesize cameraCalibrationData = _cameraCalibrationData;

- (id) initWithData: (NSData *)data
             width: (NSUInteger)width
            height: (NSUInteger)height
{
  if ((self = [super init]))
    {
      if (!height || !width || width > NSUIntegerMax / height / sizeof(float) ||
          [data length] != width * height * sizeof(float))
        {
          RELEASE(self);
          return nil;
        }
      ASSIGNCOPY(_depthDataMap, data);
      _width = width;
      _height = height;
    }
  return self;
}

- (float) valueAtX: (NSUInteger)x y: (NSUInteger)y
{
  if (x >= _width || y >= _height)
    return NAN;
  return ((const float *)[_depthDataMap bytes])[y * _width + x];
}

- (void) dealloc
{
  RELEASE(_depthDataMap);
  RELEASE(_cameraCalibrationData);
  DEALLOC
}

@end
#endif
