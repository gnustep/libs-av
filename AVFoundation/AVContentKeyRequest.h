/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVContentKeyRequest_h_GNUSTEP_INCLUDE
#define _AVContentKeyRequest_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)
@class AVContentKeyResponse;
typedef NS_ENUM(NSInteger, AVContentKeyRequestStatus) {
  AVContentKeyRequestStatusRequestingResponse,
  AVContentKeyRequestStatusReceivedResponse,
  AVContentKeyRequestStatusFailed,
  AVContentKeyRequestStatusCancelled
};

@interface AVContentKeyRequest : NSObject
{
  id _identifier;
  NSData *_initializationData;
  NSDictionary *_options;
  AVContentKeyResponse *_response;
  NSError *_error;
  NSInteger _status;
}
@property (nonatomic, readonly) id identifier;
@property (nonatomic, readonly) NSData *initializationData;
@property (nonatomic, readonly) NSDictionary *options;
@property (nonatomic, readonly) AVContentKeyResponse *response;
@property (nonatomic, readonly) NSError *error;
@property (nonatomic, readonly) NSInteger status;

- (id) initWithIdentifier: (id)identifier
      initializationData: (NSData *)data
                 options: (NSDictionary *)options;

- (void) processContentKeyResponse: (AVContentKeyResponse *)response;

- (void) processContentKeyResponseError: (NSError *)error;

- (void) cancel;
@end
#endif
#endif
