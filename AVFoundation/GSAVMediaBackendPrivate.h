/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _GSAVMediaBackendPrivate_h_GNUSTEP_INCLUDE
#define _GSAVMediaBackendPrivate_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>
#import <AVFoundation/GSAVSampleBuffer.h>
#import <AVFoundation/GSAVMediaSettings.h>
#import <AVFoundation/AVAudioTypes.h>
#import <AVFoundation/AVMediaFormat.h>
#import <AVFoundation/AVError.h>

NSError *GSAVMediaError(NSString *message, int result);
BOOL GSAVValidateTimeRange(CMTimeRange range);
GSAVSampleBuffer *GSAVCreateID3Sample(NSData *data, CMTime time);

@interface GSAVDecoder : NSObject
{
  void *_state;
  NSDictionary *_settings;
  CMTimeRange _range;
  BOOL _atEnd;
}

- (id) initWithURL: (NSURL *)URL streamIndex: (int)index
          settings: (NSDictionary *)settings timeRange: (CMTimeRange)range
             error: (NSError **)error;
- (GSAVSampleBuffer *) copyNextSampleWithError: (NSError **)error;
- (BOOL) atEnd;

@end

@interface GSAVMuxer : NSObject
{
  void *_state;
  NSString *_temporaryPath;
  NSURL *_destination;
  NSMutableArray *_pending;
  CMTime _sessionStart;
}

- (id) initWithURL: (NSURL *)URL fileType: (NSString *)fileType
      mediaTypes: (NSArray *)mediaTypes settings: (NSArray *)settings
           error: (NSError **)error;
- (void) setSessionStart: (CMTime)time;
- (BOOL) canAcceptInput: (NSUInteger)index;
- (BOOL) appendSample: (GSAVSampleBuffer *)sample input: (NSUInteger)index
               error: (NSError **)error;
- (BOOL) finishWithError: (NSError **)error;

@end

#endif
