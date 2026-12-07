/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVAssetDownloadURLSession_h_GNUSTEP_INCLUDE
#define _AVAssetDownloadURLSession_h_GNUSTEP_INCLUDE

#import <Foundation/NSURLSession.h>
#import <AVFoundation/AVAssetDownloadTask.h>
#import <AVFoundation/AVAssetDownloadConfiguration.h>

#if GS_HAVE_NSURLSESSION
#if OS_API_VERSION(MAC_OS_X_VERSION_10_9, GS_API_LATEST)

@protocol AVAssetDownloadDelegate <NSURLSessionTaskDelegate>

@optional
- (void) URLSession: (NSURLSession *)session
 assetDownloadTask: (AVAssetDownloadTask *)task
 didFinishDownloadingToURL: (NSURL *)location;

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

+ (id) sessionWithConfiguration: (NSURLSessionConfiguration *)configuration
         assetDownloadDelegate: (id<AVAssetDownloadDelegate>)delegate
                 delegateQueue: (NSOperationQueue *)queue;
- (AVAssetDownloadTask *) assetDownloadTaskWithURLAsset: (AVURLAsset *)asset
                                      destinationURL: (NSURL *)destinationURL
                                             options: (NSDictionary *)options;
- (AVAssetDownloadTask *) assetDownloadTaskWithURLAsset: (AVURLAsset *)asset
                                          assetTitle: (NSString *)title
                                    assetArtworkData: (NSData *)artwork
                                             options: (NSDictionary *)options;
- (AVAssetDownloadTask *) assetDownloadTaskWithConfiguration:
  (AVAssetDownloadConfiguration *)configuration;

@end

#endif
#endif

#endif
