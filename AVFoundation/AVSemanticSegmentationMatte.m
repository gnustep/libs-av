/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVSemanticSegmentationMatte.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVSemanticSegmentationMatte
@synthesize mattingImage = _mattingImage;
@synthesize width = _width;
@synthesize height = _height;
@synthesize matteType = _matteType;

- (id) initWithData: (NSData *)data
             width: (NSUInteger)width
            height: (NSUInteger)height
{
  if ((self = [super init]))
    {
      if (!height || !width
          || width > NSUIntegerMax / height / sizeof(unsigned char) ||
          [data length] != width * height * sizeof(unsigned char))
        {
          RELEASE(self);
          return nil;
        }
      ASSIGNCOPY(_mattingImage, data);
      _width = width;
      _height = height;
    }
  return self;
}

- (float) valueAtX: (NSUInteger)x y: (NSUInteger)y
{
  if (x >= _width || y >= _height)
    return NAN;
  return ((const unsigned char *)[_mattingImage bytes])[y * _width + x] / 255.0f;
}

- (void) dealloc
{
  RELEASE(_mattingImage);
  RELEASE(_matteType);
  DEALLOC
}

@end
#endif
