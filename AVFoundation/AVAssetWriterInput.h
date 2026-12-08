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

/**
 * Returns an autoreleased writer input for <var>mediaType</var> and
 * <var>settings</var>. Nil settings request compressed passthrough. Returns
 * nil for unsupported media types.
 */
+ (id) assetWriterInputWithMediaType: (NSString *)mediaType
                    outputSettings: (NSDictionary *)settings;

/**
 * Initializes an audio, video, or metadata input, copying its media type
 * and output settings. Nil settings request compressed passthrough. Returns
 * nil for unsupported media types.
 */
- (id) initWithMediaType: (NSString *)mediaType
         outputSettings: (NSDictionary *)settings;

/**
 * Returns the media type identifier, such as AVMediaTypeAudio.
 */
- (NSString *) mediaType;

/**
 * Returns the output format settings; nil requests compressed sample
 * passthrough for asset I/O.
 */
- (NSDictionary *) outputSettings;

/**
 * Returns YES if the writer session is active and this unfinished input can
 * accept another sample.
 */
- (BOOL) isReadyForMoreMediaData;

/**
 * Appends <var>sample</var> to the writer. Returns YES on success, or NO
 * when not ready or on failure; inspect the writer's error for a failure
 * reason.
 */
- (BOOL) appendSampleBuffer: (GSAVSampleBuffer *)sample;

/**
 * Marks this input as finished so that no more samples may be appended.
 */
- (void) markAsFinished;

/**
 * Returns the stored preference for real-time media delivery.
 */
- (BOOL) expectsMediaDataInRealTime;

/**
 * Stores <var>expects</var> as the preference for real-time media delivery.
 */
- (void) setExpectsMediaDataInRealTime: (BOOL)expects;

@end

#endif
