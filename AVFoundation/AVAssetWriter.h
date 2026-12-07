/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVAssetWriter_h_GNUSTEP_INCLUDE
#define _AVAssetWriter_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>
#import <AVFoundation/AVTime.h>
#import <AVFoundation/AVAssetWriterInput.h>

typedef enum
{
  AVAssetWriterStatusUnknown, AVAssetWriterStatusWriting,
  AVAssetWriterStatusCompleted, AVAssetWriterStatusFailed,
  AVAssetWriterStatusCancelled
} AVAssetWriterStatus;

@interface AVAssetWriter : NSObject
{
  NSURL *_outputURL;
  NSString *_outputFileType;
  NSMutableArray *_inputs;
  NSError *_error;
  AVAssetWriterStatus _status;
  id _muxer;
  BOOL _sessionStarted;
}

+ (id) assetWriterWithURL: (NSURL *)URL fileType: (NSString *)fileType
                   error: (NSError **)error;
- (id) initWithURL: (NSURL *)URL fileType: (NSString *)fileType
             error: (NSError **)error;
- (NSURL *) outputURL;
- (NSString *) outputFileType;
- (NSArray *) inputs;
- (AVAssetWriterStatus) status;
- (NSError *) error;
- (BOOL) canAddInput: (AVAssetWriterInput *)input;
- (void) addInput: (AVAssetWriterInput *)input;
- (BOOL) startWriting;
- (void) startSessionAtSourceTime: (CMTime)time;
- (BOOL) finishWriting;
- (void) cancelWriting;

@end

#endif
