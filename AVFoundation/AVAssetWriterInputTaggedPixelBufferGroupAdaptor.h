/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVAssetWriterInputTaggedPixelBufferGroupAdaptor_h_GNUSTEP_INCLUDE
#define _AVAssetWriterInputTaggedPixelBufferGroupAdaptor_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>
#import <AVFoundation/AVAssetWriterInputPixelBufferAdaptor.h>
#import <AVFoundation/AVTime.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)
@class AVAssetWriterInput;

@interface AVAssetWriterInputTaggedPixelBufferGroupAdaptor
    : AVAssetWriterInputPixelBufferAdaptor

+ (id) assetWriterInputTaggedPixelBufferGroupAdaptorWithAssetWriterInput:
        (AVAssetWriterInput *)input
                                            sourcePixelBufferAttributes:
                                              (NSDictionary *)attributes;

/** Pass one tag mapped to an RGB24 sample. Multiview input is unsupported. */
- (BOOL) appendTaggedPixelBufferGroup: (NSDictionary *)group
                withPresentationTime: (CMTime)time;
@end
#endif
#endif
