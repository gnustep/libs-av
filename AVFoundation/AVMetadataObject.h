/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVMetadataObject_h_GNUSTEP_INCLUDE
#define _AVMetadataObject_h_GNUSTEP_INCLUDE

#import <Foundation/NSObject.h>
#import <AVFoundation/AVTime.h>
#import <Foundation/NSGeometry.h>
#import <Foundation/NSString.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVMetadataObject : NSObject
{
  CMTime _time;
  CMTime _duration;
  NSRect _bounds;
  NSString * _type;
}

/**
 * Returns the presentation time of the metadata object.
 */
- (CMTime) time;

/**
 * Returns the duration as a CMTime value.
 */
- (CMTime) duration;

/**
 * Returns the metadata object's bounds.
 */
- (NSRect) bounds;

/**
 * Returns the metadata object type identifier.
 */
- (NSString *) type;

@end

#endif

#endif
