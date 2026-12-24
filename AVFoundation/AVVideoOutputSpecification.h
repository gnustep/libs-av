/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVVideoOutputSpecification_h_GNUSTEP_INCLUDE
#define _AVVideoOutputSpecification_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)
@class AVAssetReaderTrackOutput;
@class AVAssetTrack;

@interface AVVideoOutputSpecification : NSObject
{
  NSDictionary *_pixelBufferAttributes;
}
@property (nonatomic, readonly) NSDictionary *pixelBufferAttributes;

- (id) initWithPixelBufferAttributes: (NSDictionary *)attributes;

- (AVAssetReaderTrackOutput *) outputForTrack: (AVAssetTrack *)track;
@end
#endif
#endif
