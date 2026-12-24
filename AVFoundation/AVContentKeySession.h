/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVContentKeySession_h_GNUSTEP_INCLUDE
#define _AVContentKeySession_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)
@class AVContentKeyReportGroup;
@class AVContentKeyRequest;
extern NSString *const AVContentKeySystemFairPlayStreaming;
@class AVContentKeySession;
@protocol AVContentKeySessionDelegate

- (void) contentKeySession: (AVContentKeySession *)session
  didProvideContentKeyRequest: (AVContentKeyRequest *)request;
@end

@interface AVContentKeySession : NSObject
{
  NSString *_keySystem;
  id _delegate;
  AVContentKeyReportGroup *_reportGroup;
  BOOL _expired;
}
@property (nonatomic, readonly) NSString *keySystem;
@property (nonatomic, assign) id delegate;
@property (nonatomic, readonly) AVContentKeyReportGroup *reportGroup;
@property (nonatomic, readonly) BOOL expired;

- (id) init;

+ (id) contentKeySessionWithKeySystem: (NSString *)keySystem;

- (AVContentKeyRequest *) processContentKeyRequestWithIdentifier: (id)identifier
                                             initializationData: (NSData *)data
                                                        options:
                                                          (NSDictionary *)options;

- (void) expire;
@end
#endif
#endif
