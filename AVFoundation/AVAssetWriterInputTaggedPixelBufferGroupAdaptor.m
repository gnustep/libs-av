/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVAssetWriterInputTaggedPixelBufferGroupAdaptor.h>
#import <AVFoundation/AVAssetWriterInput.h>
#import <AVFoundation/GSAVSampleBuffer.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVAssetWriterInputTaggedPixelBufferGroupAdaptor

+ (id) assetWriterInputTaggedPixelBufferGroupAdaptorWithAssetWriterInput:
        (AVAssetWriterInput *)input
                                            sourcePixelBufferAttributes:
                                              (NSDictionary *)attributes
{
  return AUTORELEASE([[self alloc] initWithAssetWriterInput: input
                                sourcePixelBufferAttributes: attributes]);
}

- (BOOL) appendTaggedPixelBufferGroup: (NSDictionary *)group
                withPresentationTime: (CMTime)time
{
  if ([group count] != 1)
    return NO;
  id sample = [[group allValues] firstObject];
  return [sample isKindOfClass: [GSAVSampleBuffer class]] &&
         [self appendPixelBuffer: sample withPresentationTime: time];
}

@end
#endif
