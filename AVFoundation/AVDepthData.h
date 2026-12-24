/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVDepthData_h_GNUSTEP_INCLUDE
#define _AVDepthData_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)
@class AVCameraCalibrationData;

@interface AVDepthData : NSObject
{
  NSData *_depthDataMap;
  NSUInteger _width;
  NSUInteger _height;
  AVCameraCalibrationData *_cameraCalibrationData;
}
@property (nonatomic, readonly) NSData *depthDataMap;
@property (nonatomic, readonly) NSUInteger width;
@property (nonatomic, readonly) NSUInteger height;
@property (nonatomic, retain) AVCameraCalibrationData *cameraCalibrationData;

- (id) initWithData: (NSData *)data
             width: (NSUInteger)width
            height: (NSUInteger)height;

- (float) valueAtX: (NSUInteger)x y: (NSUInteger)y;
@end
#endif
#endif
