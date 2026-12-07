/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVAssetImageGenerator_h_GNUSTEP_INCLUDE
#define _AVAssetImageGenerator_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>
#import <AVFoundation/AVAsset.h>
#import <AVFoundation/GSAVSampleBuffer.h>

@interface AVAssetImageGenerator : NSObject
{
  AVAsset *_asset;
  NSSize _maximumSize;
}

+ (id) assetImageGeneratorWithAsset: (AVAsset *)asset;
- (id) initWithAsset: (AVAsset *)asset;
- (AVAsset *) asset;
- (NSSize) maximumSize;
- (void) setMaximumSize: (NSSize)size;
/* GNUstep RGB sample API. This is not a CGImageRef. */
- (GSAVSampleBuffer *) copyImageAtTime: (CMTime)time
                          actualTime: (CMTime *)actualTime
                               error: (NSError **)error;

@end

#endif
