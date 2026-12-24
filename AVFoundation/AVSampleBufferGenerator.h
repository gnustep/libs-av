/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVSampleBufferGenerator_h_GNUSTEP_INCLUDE
#define _AVSampleBufferGenerator_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)
@class AVAsset;
@class AVSampleBufferGeneratorBatch;
@class AVSampleBufferRequest;
@class GSAVSampleBuffer;

@interface AVSampleBufferGenerator : NSObject
{
  AVAsset *_asset;
}
@property (nonatomic, readonly) AVAsset *asset;

- (id) initWithAsset: (AVAsset *)asset timebase: (id)timebase;

- (GSAVSampleBuffer *) createSampleBufferForRequest:
                        (AVSampleBufferRequest *)request
                                             error: (NSError **)error;

- (AVSampleBufferGeneratorBatch *) makeBatch;
@end
#endif
#endif
