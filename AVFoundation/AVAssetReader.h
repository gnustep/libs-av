/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVAssetReader_h_GNUSTEP_INCLUDE
#define _AVAssetReader_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>
#import <AVFoundation/AVAsset.h>
#import <AVFoundation/AVAssetReaderOutput.h>

typedef enum
{
  AVAssetReaderStatusUnknown, AVAssetReaderStatusReading,
  AVAssetReaderStatusCompleted, AVAssetReaderStatusFailed,
  AVAssetReaderStatusCancelled
} AVAssetReaderStatus;

@interface AVAssetReader : NSObject
{
  AVAsset *_asset;
  NSMutableArray *_outputs;
  NSError *_error;
  AVAssetReaderStatus _status;
  CMTimeRange _timeRange;
}

/**
 * Returns an autoreleased reader for a readable local <var>asset</var>.
 * Returns nil and supplies <var>error</var> when non-NULL if the asset or
 * FFmpeg backend is unavailable.
 */
+ (id) assetReaderWithAsset: (AVAsset *)asset error: (NSError **)error;

/**
 * Initializes a reader for a local <var>asset</var> with media tracks.
 * Returns nil and supplies <var>error</var> when non-NULL if the asset
 * cannot be read or FFmpeg is unavailable.
 */
- (id) initWithAsset: (AVAsset *)asset error: (NSError **)error;

/**
 * Returns the asset associated with the receiver.
 */
- (AVAsset *) asset;

/**
 * Returns the outputs associated with the receiver.
 */
- (NSArray *) outputs;

/**
 * Returns the receiver's current processing or playback status.
 */
- (AVAssetReaderStatus) status;

/**
 * Returns the most recent operation error, or nil if no error is recorded.
 */
- (NSError *) error;

/**
 * Returns the time range to which the receiver applies.
 */
- (CMTimeRange) timeRange;

/**
 * Sets <var>range</var> before processing starts. Raises
 * NSInvalidArgumentException for an invalid range or if processing has
 * already started.
 */
- (void) setTimeRange: (CMTimeRange)range;

/**
 * Returns YES if reading has not started and <var>output</var> is an
 * unattached track output for this asset.
 */
- (BOOL) canAddOutput: (AVAssetReaderOutput *)output;

/**
 * Adds <var>output</var> before reading starts. Raises
 * NSInvalidArgumentException if it is already attached or is not a track
 * output for this asset.
 */
- (void) addOutput: (AVAssetReaderOutput *)output;

/**
 * Opens the configured track decoders and returns YES on success. Returns
 * NO if reading has already started or setup fails; inspect -error for
 * setup failures.
 */
- (BOOL) startReading;

/**
 * Cancels unfinished reading and releases its decoders.
 */
- (void) cancelReading;

@end

#endif
