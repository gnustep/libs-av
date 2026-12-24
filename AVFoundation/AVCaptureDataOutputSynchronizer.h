/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVCaptureDataOutputSynchronizer_h_GNUSTEP_INCLUDE
#define _AVCaptureDataOutputSynchronizer_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)
@class AVCaptureOutput;
@class AVCaptureSynchronizedData;

@interface AVCaptureDataOutputSynchronizer : NSObject
{
  NSMutableDictionary *_pending;
  double _time;
  NSArray *_dataOutputs;
}
@property (nonatomic, readonly) NSArray *dataOutputs;

- (id) initWithDataOutputs: (NSArray *)outputs;

- (NSArray *) appendData: (AVCaptureSynchronizedData *)data
              forOutput: (AVCaptureOutput *)output;
@end
#endif
#endif
