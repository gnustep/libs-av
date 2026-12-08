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

/**
 * Returns an autoreleased writer for local <var>URL</var> and
 * <var>fileType</var>. Returns nil and supplies <var>error</var> when non-
 * NULL for an unsupported destination, file type, or missing FFmpeg
 * backend.
 */
+ (id) assetWriterWithURL: (NSURL *)URL fileType: (NSString *)fileType
                   error: (NSError **)error;

/**
 * Initializes a writer for local <var>URL</var> and <var>fileType</var>.
 * Returns nil and supplies <var>error</var> when non-NULL for an
 * unsupported destination, file type, or missing FFmpeg backend.
 */
- (id) initWithURL: (NSURL *)URL fileType: (NSString *)fileType
             error: (NSError **)error;

/**
 * Returns the destination URL for the output media.
 */
- (NSURL *) outputURL;

/**
 * Returns the output container's file type identifier.
 */
- (NSString *) outputFileType;

/**
 * Returns the inputs associated with the receiver.
 */
- (NSArray *) inputs;

/**
 * Returns the receiver's current processing or playback status.
 */
- (AVAssetWriterStatus) status;

/**
 * Returns the most recent operation error, or nil if no error is recorded.
 */
- (NSError *) error;

/**
 * Returns YES if writing has not started and <var>input</var> is an
 * unattached, unfinished writer input.
 */
- (BOOL) canAddInput: (AVAssetWriterInput *)input;

/**
 * Adds <var>input</var> before writing starts. Raises
 * NSInvalidArgumentException for an attached or finished input or an active
 * writer.
 */
- (void) addInput: (AVAssetWriterInput *)input;

/**
 * Opens the output muxer and returns YES on success. Returns NO if writing
 * has already started or setup fails; inspect -error for setup failures.
 */
- (BOOL) startWriting;

/**
 * Starts the writing session at numeric, epoch-zero <var>time</var> after
 * -startWriting. An invalid time or repeated session start changes the
 * writer to failed status.
 */
- (void) startSessionAtSourceTime: (CMTime)time;

/**
 * Synchronously flushes pending media and completes the destination file.
 * Returns YES on success or NO if the writer is not writing or finalization
 * fails; inspect -error for failure details.
 */
- (BOOL) finishWriting;

/**
 * Cancels an unstarted or active writer and discards its pending output.
 */
- (void) cancelWriting;

@end

#endif
