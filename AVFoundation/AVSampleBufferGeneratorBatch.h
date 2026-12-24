/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVSampleBufferGeneratorBatch_h_GNUSTEP_INCLUDE
#define _AVSampleBufferGeneratorBatch_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)
@class AVSampleBufferGenerator;
@class AVSampleBufferRequest;

@interface AVSampleBufferGeneratorBatch : NSObject
{
  NSMutableArray *_requests;
  AVSampleBufferGenerator *_generator;
}
@property (nonatomic, readonly) AVSampleBufferGenerator *generator;

- (id) initWithGenerator: (AVSampleBufferGenerator *)generator;

- (void) addRequest: (AVSampleBufferRequest *)request;

- (NSArray *) generateWithError: (NSError **)error;
@end
#endif
#endif
