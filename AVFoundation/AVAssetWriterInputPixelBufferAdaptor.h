/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVAssetWriterInputPixelBufferAdaptor_h_GNUSTEP_INCLUDE
#define _AVAssetWriterInputPixelBufferAdaptor_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>
#import <AVFoundation/AVTime.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)
@class AVAssetWriterInput;
@class GSAVSampleBuffer;

@interface AVAssetWriterInputPixelBufferAdaptor : NSObject
{
  AVAssetWriterInput *_assetWriterInput;
  NSDictionary *_sourcePixelBufferAttributes;
}
@property (nonatomic, readonly) AVAssetWriterInput *assetWriterInput;
@property (nonatomic, readonly) NSDictionary *sourcePixelBufferAttributes;

+ (id) assetWriterInputPixelBufferAdaptorWithAssetWriterInput:
        (AVAssetWriterInput *)input
                                 sourcePixelBufferAttributes:
                                   (NSDictionary *)attributes;

- (id) initWithAssetWriterInput: (AVAssetWriterInput *)input
   sourcePixelBufferAttributes: (NSDictionary *)attributes;

- (BOOL) appendPixelBuffer: (GSAVSampleBuffer *)sample
     withPresentationTime: (CMTime)time;
@end
#endif
#endif
