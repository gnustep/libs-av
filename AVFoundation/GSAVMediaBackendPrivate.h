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

#ifdef AVFOUNDATION_HAVE_FFMPEG_MEDIA
// One decoder per EIA-608 stream. Returns ASS events for completed captions.
@interface GSAVClosedCaptionDecoder : NSObject
{
  void *_context;
}
- (id) initWithSample: (GSAVSampleBuffer *)sample;
- (NSArray *) decodeSample: (GSAVSampleBuffer *)sample timeRange: (CMTimeRange *)range;
@end
#endif

@interface GSAVDecoder : NSObject
{
  void *_state;
  NSDictionary *_settings;
  CMTimeRange _range;
  BOOL _atEnd;
}

/**
 * Opens stream <var>index</var> of <var>URL</var> for the requested
 * <var>range</var>. Nil <var>settings</var> requests compressed packets; a
 * dictionary requests decoding. Returns nil and supplies <var>error</var>
 * when non-NULL on failure.
 */
- (id) initWithURL: (NSURL *)URL streamIndex: (int)index
          settings: (NSDictionary *)settings timeRange: (CMTimeRange)range
             error: (NSError **)error;

/**
 * Returns the next retained media sample, or nil at end of input or on
 * failure. Supplies <var>error</var> when non-NULL on failure. The caller
 * must release a returned sample.
 */
- (GSAVSampleBuffer *) copyNextSampleWithError: (NSError **)error;

/**
 * Returns YES once the decoder has reached the end of its input range.
 */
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

/**
 * Opens a muxer for <var>URL</var> and <var>fileType</var> using parallel
 * <var>mediaTypes</var> and <var>settings</var> arrays. Returns nil and
 * supplies <var>error</var> when non-NULL on failure.
 */
- (id) initWithURL: (NSURL *)URL fileType: (NSString *)fileType
      mediaTypes: (NSArray *)mediaTypes settings: (NSArray *)settings
           error: (NSError **)error;

/**
 * Sets the source timestamp origin to <var>time</var>.
 */
- (void) setSessionStart: (CMTime)time;

/**
 * Returns YES if input <var>index</var> can accept another sample.
 */
- (BOOL) canAcceptInput: (NSUInteger)index;

/**
 * Appends <var>sample</var> to input <var>index</var>. Returns NO for
 * backpressure or failure, supplying <var>error</var> when non-NULL on
 * failure.
 */
- (BOOL) appendSample: (GSAVSampleBuffer *)sample input: (NSUInteger)index
               error: (NSError **)error;

/**
 * Flushes encoded data and completes the destination file. Returns YES on
 * success, or NO and supplies <var>error</var> when non-NULL on failure.
 */
- (BOOL) finishWithError: (NSError **)error;

@end

#endif
