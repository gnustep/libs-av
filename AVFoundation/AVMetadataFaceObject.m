/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVMetadataFaceObject.h>
#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVMetadataFaceObject

- (id) init
{
  self = [super init];
  if (self != nil)
    {
      _faceID = 0;
      _hasRollAngle = NO;
      _rollAngle = 0;
      _hasYawAngle = NO;
      _yawAngle = 0;
    }
  return self;
}

- (NSInteger) faceID
{
  return _faceID;
}

- (BOOL) hasRollAngle
{
  return _hasRollAngle;
}

- (double) rollAngle
{
  return _rollAngle;
}

- (BOOL) hasYawAngle
{
  return _hasYawAngle;
}

- (double) yawAngle
{
  return _yawAngle;
}

@end

#endif
