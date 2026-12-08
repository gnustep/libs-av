/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVAssetDownloadTask_h_GNUSTEP_INCLUDE
#define _AVAssetDownloadTask_h_GNUSTEP_INCLUDE

#import <Foundation/NSURLSession.h>

@class AVURLAsset;
@class NSCondition;

#if GS_HAVE_NSURLSESSION
#if OS_API_VERSION(MAC_OS_X_VERSION_10_9, GS_API_LATEST)

extern NSString * const AVAssetDownloadTaskMinimumRequiredMediaBitrateKey;
extern NSString * const AVAssetDownloadTaskMinimumRequiredPresentationSizeKey;
extern NSString * const AVAssetDownloadTaskMediaSelectionKey;
extern NSString * const
  AVAssetDownloadTaskMediaSelectionPrefersMultichannelKey;
extern NSString * const AVAssetDownloadTaskPrefersLosslessAudioKey;
extern NSString * const AVAssetDownloadTaskPrefersHDRKey;

@interface AVAssetDownloadTask : NSURLSessionTask
{
@private
  AVURLAsset *_downloadAsset;
  NSURL *_downloadDestination;
  NSDictionary *_downloadOptions;
  NSCondition *_downloadCondition;
  NSProgress *_downloadProgress;
  NSError *_downloadError;
  NSURLSessionTaskState _downloadState;
  NSUInteger _downloadIdentifier;
  NSUInteger _downloadSuspendCount;
  int64_t _downloadBytesReceived;
  int64_t _downloadBytesExpected;
  BOOL _downloadWorkerStarted;
  id _downloadSession;
}

/**
 * Returns the URL asset being downloaded.
 */
- (AVURLAsset *) URLAsset;

/**
 * Returns the local destination URL for the downloaded media.
 */
- (NSURL *) destinationURL;

/**
 * Returns the options supplied when the receiver was created.
 */
- (NSDictionary *) options;

/**
 * Returns an empty array; the local file copy implementation does not
 * report media time ranges.
 */
- (NSArray *) loadedTimeRanges;

@end

#endif
#endif

#endif
