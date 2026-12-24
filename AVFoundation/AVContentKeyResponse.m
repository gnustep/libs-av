/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVContentKeyResponse.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVContentKeyResponse
@synthesize data = _data;

+ (id) contentKeyResponseWithFairPlayStreamingKeyResponseData: (NSData *)data
{
  if (![data length])
    return nil;
  AVContentKeyResponse *r = AUTORELEASE([self new]);
  r->_data = [data copy];
  return r;
}

- (void) dealloc
{
  RELEASE(_data);
  DEALLOC
}

@end
#endif
