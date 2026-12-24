/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVContentKeyReportGroup.h>
#import <AVFoundation/AVContentKeyRequest.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVContentKeyReportGroup

- (id) init
{
  if ((self = [super init]))
    {
      _requests = [NSMutableArray new];
    }
  return self;
}

- (void) addContentKeyRequest: (AVContentKeyRequest *)request
{
  if (request && ![_requests containsObject: request])
    [_requests addObject: request];
}

- (NSArray *) contentKeyRequests
{
  return AUTORELEASE([_requests copy]);
}

- (void) expire
{
  for (AVContentKeyRequest *request in _requests)
    [request cancel];
  [_requests removeAllObjects];
}

- (void) dealloc
{
  RELEASE(_requests);
  DEALLOC
}

@end
#endif
