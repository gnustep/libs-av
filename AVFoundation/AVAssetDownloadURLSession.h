/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVAssetDownloadURLSession_h_GNUSTEP_INCLUDE
#define _AVAssetDownloadURLSession_h_GNUSTEP_INCLUDE

#import <Foundation/NSURLSession.h>
#import <AVFoundation/AVAggregateAssetDownloadTask.h>
#import <AVFoundation/AVAssetDownloadConfiguration.h>

#if GS_HAVE_NSURLSESSION
#if OS_API_VERSION(MAC_OS_X_VERSION_10_9, GS_API_LATEST)

@class AVMediaSelection;
@protocol AVAssetDownloadDelegate <NSURLSessionTaskDelegate>

@optional

/**
 * Notifies the delegate on the session's delegate queue that
 * <var>task</var> finished downloading to local <var>location</var>.
 */
- (void) URLSession: (NSURLSession *)session
 assetDownloadTask: (AVAssetDownloadTask *)task
 didFinishDownloadingToURL: (NSURL *)location;

/** Reports each embedded selection after the shared file is committed. */
- (void) URLSession: (NSURLSession *)session
 aggregateAssetDownloadTask: (AVAggregateAssetDownloadTask *)task
 didCompleteForMediaSelection: (AVMediaSelection *)selection;

@end

@interface AVAssetDownloadURLSession : NSURLSession
{
  NSURLSessionConfiguration *_assetConfiguration;
  id _assetDelegate;
  NSOperationQueue *_assetDelegateQueue;
  NSMutableArray *_assetTasks;
  NSString *_assetSessionDescription;
  BOOL _assetInvalidating;
  BOOL _assetInvalidationSent;
}

/**
 * Returns an autoreleased asset download session using a copy of
 * <var>configuration</var>, retaining <var>delegate</var> and
 * <var>queue</var>. A nil queue creates a serial operation queue for
 * callbacks.
 */
+ (id) sessionWithConfiguration: (NSURLSessionConfiguration *)configuration
         assetDownloadDelegate: (id<AVAssetDownloadDelegate>)delegate
                 delegateQueue: (NSOperationQueue *)queue;

/**
 * Returns a suspended task to copy <var>asset</var> to local
 * <var>destinationURL</var>, storing <var>options</var>. Call resume to
 * start. Unsupported transfers fail when run. Returns nil if the session is
 * invalidating.
 */
- (AVAssetDownloadTask *) assetDownloadTaskWithURLAsset: (AVURLAsset *)asset
                                      destinationURL: (NSURL *)destinationURL
                                             options: (NSDictionary *)options;

/**
 * Returns a suspended task for <var>asset</var> with a unique local cache
 * destination and task description <var>title</var>. Copies
 * <var>artwork</var> into the stored options. Returns nil for a missing
 * title or source URL, cache directory failure, or an invalidating session.
 */
- (AVAssetDownloadTask *) assetDownloadTaskWithURLAsset: (AVURLAsset *)asset
                                          assetTitle: (NSString *)title
                                    assetArtworkData: (NSData *)artwork
                                             options: (NSDictionary *)options;

/**
 * Returns a suspended task using <var>configuration</var>. Returns nil for
 * unsupported variant qualifiers, media selections, interstitial downloads,
 * or an invalidating session.
 */
- (AVAssetDownloadTask *) assetDownloadTaskWithConfiguration:
  (AVAssetDownloadConfiguration *)configuration;

/** All selections must belong to the same self-contained local asset.
 * One copy includes every embedded track. */
- (AVAggregateAssetDownloadTask *) aggregateAssetDownloadTaskWithURLAsset: (AVURLAsset *)asset
    mediaSelections: (NSArray *)selections
         assetTitle: (NSString *)title
   assetArtworkData: (NSData *)artwork
            options: (NSDictionary *)options;

@end

#endif
#endif

#endif
