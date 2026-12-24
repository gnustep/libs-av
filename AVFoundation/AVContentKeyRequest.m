/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVContentKeyRequest.h>
#import <AVFoundation/AVContentKeyResponse.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVContentKeyRequest
@synthesize identifier = _identifier;
@synthesize initializationData = _initializationData;
@synthesize options = _options;
@synthesize response = _response;
@synthesize error = _error;
@synthesize status = _status;

- (id) initWithIdentifier: (id)identifier
      initializationData: (NSData *)data
                 options: (NSDictionary *)options
{
  if ((self = [super init]))
    {
      ASSIGN(_identifier, identifier);
      ASSIGNCOPY(_initializationData, data);
      ASSIGNCOPY(_options, options);
      _status = AVContentKeyRequestStatusRequestingResponse;
    }
  return self;
}

- (void) processContentKeyResponse: (AVContentKeyResponse *)response
{
  @synchronized(self)
  {
    if (_status == AVContentKeyRequestStatusRequestingResponse && [response data])
      {
        ASSIGN(_response, response);
        _status = AVContentKeyRequestStatusReceivedResponse;
      }
  }
}

- (void) processContentKeyResponseError: (NSError *)error
{
  @synchronized(self)
  {
    if (_status == AVContentKeyRequestStatusRequestingResponse && error)
      {
        ASSIGN(_error, error);
        _status = AVContentKeyRequestStatusFailed;
      }
  }
}

- (void) cancel
{
  @synchronized(self)
  {
    if (_status == AVContentKeyRequestStatusRequestingResponse)
      _status = AVContentKeyRequestStatusCancelled;
  }
}

- (void) dealloc
{
  RELEASE(_identifier);
  RELEASE(_initializationData);
  RELEASE(_options);
  RELEASE(_response);
  RELEASE(_error);
  DEALLOC
}

@end
#endif
