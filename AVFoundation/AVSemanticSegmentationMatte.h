/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVSemanticSegmentationMatte_h_GNUSTEP_INCLUDE
#define _AVSemanticSegmentationMatte_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVSemanticSegmentationMatte : NSObject
{
  NSData *_mattingImage;
  NSUInteger _width;
  NSUInteger _height;
  NSString *_matteType;
}
@property (nonatomic, readonly) NSData *mattingImage;
@property (nonatomic, readonly) NSUInteger width;
@property (nonatomic, readonly) NSUInteger height;
@property (nonatomic, copy) NSString *matteType;

- (id) initWithData: (NSData *)data
             width: (NSUInteger)width
            height: (NSUInteger)height;

- (float) valueAtX: (NSUInteger)x y: (NSUInteger)y;
@end
#endif
#endif
