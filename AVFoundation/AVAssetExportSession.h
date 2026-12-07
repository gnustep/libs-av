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

+ (NSArray *) allExportPresets;
+ (NSArray *) exportPresetsCompatibleWithAsset: (AVAsset *)asset;
- (id) initWithAsset: (AVAsset *)asset presetName: (NSString *)preset;
- (AVAsset *) asset;
- (NSString *) presetName;
- (NSURL *) outputURL;
- (void) setOutputURL: (NSURL *)URL;
- (NSString *) outputFileType;
- (void) setOutputFileType: (NSString *)fileType;
- (NSArray *) supportedFileTypes;
- (CMTimeRange) timeRange;
- (void) setTimeRange: (CMTimeRange)range;
- (AVAssetExportSessionStatus) status;
- (NSError *) error;
- (float) progress;
/* Synchronous GNUstep entry point, callable on a worker thread. */
- (BOOL) exportAndReturnError: (NSError **)error;
- (void) cancelExport;

@end

#endif
