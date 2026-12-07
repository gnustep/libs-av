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

+ (id) assetReaderWithAsset: (AVAsset *)asset error: (NSError **)error;
- (id) initWithAsset: (AVAsset *)asset error: (NSError **)error;
- (AVAsset *) asset;
- (NSArray *) outputs;
- (AVAssetReaderStatus) status;
- (NSError *) error;
- (CMTimeRange) timeRange;
- (void) setTimeRange: (CMTimeRange)range;
- (BOOL) canAddOutput: (AVAssetReaderOutput *)output;
- (void) addOutput: (AVAssetReaderOutput *)output;
- (BOOL) startReading;
- (void) cancelReading;

@end

#endif
