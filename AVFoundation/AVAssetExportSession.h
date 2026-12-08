/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVAssetExportSession_h_GNUSTEP_INCLUDE
#define _AVAssetExportSession_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>
#import <AVFoundation/AVAsset.h>

extern NSString * const AVAssetExportPresetPassthrough;
extern NSString * const AVAssetExportPresetHighestQuality;
extern NSString * const AVAssetExportPresetAppleM4A;

typedef enum
{
  AVAssetExportSessionStatusUnknown, AVAssetExportSessionStatusWaiting,
  AVAssetExportSessionStatusExporting, AVAssetExportSessionStatusCompleted,
  AVAssetExportSessionStatusFailed, AVAssetExportSessionStatusCancelled
} AVAssetExportSessionStatus;

@interface AVAssetExportSession : NSObject
{
  AVAsset *_asset;
  NSString *_presetName;
  NSURL *_outputURL;
  NSString *_outputFileType;
  NSError *_error;
  CMTimeRange _timeRange;
  AVAssetExportSessionStatus _status;
  float _progress;
  id _reader;
  id _writer;
}

/**
 * Returns supported export preset names, or an empty array when the FFmpeg
 * backend is unavailable.
 */
+ (NSArray *) allExportPresets;

/**
 * Returns available export presets for <var>asset</var>, or an empty array
 * if the asset has no tracks.
 */
+ (NSArray *) exportPresetsCompatibleWithAsset: (AVAsset *)asset;

/**
 * Initializes an export session for <var>asset</var> using
 * <var>preset</var>. Returns nil if the preset is not available for the
 * asset.
 */
- (id) initWithAsset: (AVAsset *)asset presetName: (NSString *)preset;

/**
 * Returns the asset associated with the receiver.
 */
- (AVAsset *) asset;

/**
 * Returns the export preset selected at initialization.
 */
- (NSString *) presetName;

/**
 * Returns the destination URL for the output media.
 */
- (NSURL *) outputURL;

/**
 * Copies <var>URL</var> as the export destination. Raises
 * NSInternalInconsistencyException if export has already started.
 */
- (void) setOutputURL: (NSURL *)URL;

/**
 * Returns the output container's file type identifier.
 */
- (NSString *) outputFileType;

/**
 * Copies <var>fileType</var> as the export container type. Raises
 * NSInternalInconsistencyException if export has already started.
 */
- (void) setOutputFileType: (NSString *)fileType;

/**
 * Returns the output file types supported by the selected export preset.
 */
- (NSArray *) supportedFileTypes;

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
 * Returns the receiver's current processing or playback status.
 */
- (AVAssetExportSessionStatus) status;

/**
 * Returns the most recent operation error, or nil if no error is recorded.
 */
- (NSError *) error;

/**
 * Returns export progress from 0.0 to 1.0.
 */
- (float) progress;
/* Synchronous GNUstep entry point, callable on a worker thread. */

/**
 * Synchronously exports the configured time range to the output URL.
 * Returns YES on completion, or NO on failure or cancellation. Supplies the
 * recorded error through <var>error</var> when non-NULL.
 */
- (BOOL) exportAndReturnError: (NSError **)error;

/**
 * Cancels an unfinished export and stops its reader and writer.
 */
- (void) cancelExport;

@end

#endif
