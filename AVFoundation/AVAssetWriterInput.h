/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVAssetWriterInput_h_GNUSTEP_INCLUDE
#define _AVAssetWriterInput_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>
#import <AVFoundation/GSAVSampleBuffer.h>

@class AVAssetWriter;

@interface AVAssetWriterInput : NSObject
{
  NSString *_mediaType;
  NSDictionary *_outputSettings;
  AVAssetWriter *_writer;
  BOOL _finished;
  BOOL _expectsMediaDataInRealTime;
}

+ (id) assetWriterInputWithMediaType: (NSString *)mediaType
                    outputSettings: (NSDictionary *)settings;
- (id) initWithMediaType: (NSString *)mediaType
         outputSettings: (NSDictionary *)settings;
- (NSString *) mediaType;
- (NSDictionary *) outputSettings;
- (BOOL) isReadyForMoreMediaData;
- (BOOL) appendSampleBuffer: (GSAVSampleBuffer *)sample;
- (void) markAsFinished;
- (BOOL) expectsMediaDataInRealTime;
- (void) setExpectsMediaDataInRealTime: (BOOL)expects;

@end

#endif
