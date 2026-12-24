/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVAsynchronousCIImageFilteringRequest_h_GNUSTEP_INCLUDE
#define _AVAsynchronousCIImageFilteringRequest_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>
#import <AVFoundation/AVTime.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)
@class GSAVSampleBuffer;

@interface AVAsynchronousCIImageFilteringRequest : NSObject
{
  GSAVSampleBuffer *_sourceImage;
  GSAVSampleBuffer *_resultImage;
  NSError *_error;
  BOOL _finished;
}
@property (nonatomic, readonly) GSAVSampleBuffer *sourceImage;
@property (nonatomic, readonly) GSAVSampleBuffer *resultImage;
@property (nonatomic, readonly) NSError *error;
@property (nonatomic, readonly) BOOL finished;

- (id) initWithSourceImage: (GSAVSampleBuffer *)image;

- (CMTime) compositionTime;

- (void) finishWithImage: (GSAVSampleBuffer *)image context: (id)context;

- (void) finishWithError: (NSError *)error;
@end
#endif
#endif
