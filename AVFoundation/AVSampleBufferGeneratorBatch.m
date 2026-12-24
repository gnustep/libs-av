/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVSampleBufferGeneratorBatch.h>
#import <AVFoundation/AVSampleBufferGenerator.h>
#import <AVFoundation/AVSampleBufferRequest.h>
#import <AVFoundation/GSAVSampleBuffer.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVSampleBufferGeneratorBatch
@synthesize generator = _generator;

- (id) initWithGenerator: (AVSampleBufferGenerator *)generator
{
  if ((self = [super init]))
    {
      ASSIGN(_generator, generator);
      _requests = [NSMutableArray new];
    }
  return self;
}

- (void) addRequest: (AVSampleBufferRequest *)request
{
  if (request)
    [_requests addObject: request];
}

- (NSArray *) generateWithError: (NSError **)error
{
  NSMutableArray *samples = [NSMutableArray array];
  for (AVSampleBufferRequest *request in _requests)
    {
      GSAVSampleBuffer *sample = [_generator createSampleBufferForRequest: request
                                                                    error: error];
      if (!sample)
        return nil;
      [samples addObject: sample];
      RELEASE(sample);
    }
  return samples;
}

- (void) dealloc
{
  RELEASE(_requests);
  RELEASE(_generator);
  DEALLOC
}

@end
#endif
