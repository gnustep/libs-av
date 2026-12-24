/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVCaptureDataOutputSynchronizer.h>
#import <AVFoundation/AVCaptureOutput.h>
#import <AVFoundation/AVCaptureSynchronizedData.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVCaptureDataOutputSynchronizer
@synthesize dataOutputs = _dataOutputs;

- (id) initWithDataOutputs: (NSArray *)outputs
{
  if ((self = [super init]))
    {
      ASSIGNCOPY(_dataOutputs, outputs);
      _pending = [NSMutableDictionary new];
    }
  return self;
}

- (NSArray *) appendData: (AVCaptureSynchronizedData *)data
              forOutput: (AVCaptureOutput *)output
{
  NSUInteger idx = [_dataOutputs indexOfObjectIdenticalTo: output];
  if (!data || !_dataOutputs || idx == NSNotFound
      || !AVTimeIsNumeric([data timestamp]))
    return nil;
  @synchronized(self)
  {
    double t = CMTimeGetSeconds([data timestamp]);
    if ([_pending count] && t < _time)
      return nil;
    if (t > _time)
      [_pending removeAllObjects];
    _time = t;
    [_pending setObject: data forKey: [NSNumber numberWithUnsignedInteger: idx]];
    if ([_pending count] != [_dataOutputs count])
      return nil;
    NSMutableArray *result = [NSMutableArray array];
    for (NSUInteger i = 0; i < [_dataOutputs count]; i++)
      [result
        addObject: [_pending objectForKey: [NSNumber numberWithUnsignedInteger: i]]];
    [_pending removeAllObjects];
    return result;
  }
}

- (void) dealloc
{
  RELEASE(_pending);
  RELEASE(_dataOutputs);
  DEALLOC
}

@end
#endif
