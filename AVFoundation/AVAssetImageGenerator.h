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

/**
 * Returns an autoreleased image generator for <var>asset</var>, or nil if
 * the asset is nil or FFmpeg is unavailable.
 */
+ (id) assetImageGeneratorWithAsset: (AVAsset *)asset;

/**
 * Initializes an image generator retaining <var>asset</var>. Returns nil if
 * the asset is nil or the FFmpeg backend is unavailable.
 */
- (id) initWithAsset: (AVAsset *)asset;

/**
 * Returns the asset associated with the receiver.
 */
- (AVAsset *) asset;

/**
 * Returns the maximum generated image dimensions; zero leaves that
 * dimension unconstrained.
 */
- (NSSize) maximumSize;

/**
 * Sets the image size limit to <var>size</var>, preserving aspect ratio.
 * Zero leaves a dimension unconstrained. Negative or nonfinite dimensions
 * raise NSInvalidArgumentException.
 */
- (void) setMaximumSize: (NSSize)size;
/* GNUstep RGB sample API. This is not a CGImageRef. */

/**
 * Returns a retained RGB video sample at or after <var>time</var>, scaled
 * to fit -maximumSize. The caller must release it. On success, fills
 * <var>actualTime</var> when non-NULL. Returns nil and supplies
 * <var>error</var> when non-NULL on failure.
 */
- (GSAVSampleBuffer *) copyImageAtTime: (CMTime)time
                          actualTime: (CMTime *)actualTime
                               error: (NSError **)error;

@end

#endif
