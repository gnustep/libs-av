/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVPersistableContentKeyRequest.h>
#import "GSAVMediaBackendPrivate.h"

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVPersistableContentKeyRequest

- (NSData *) persistableContentKeyFromKeyVendorResponse: (NSData *)response
                                               options: (NSDictionary *)options
                                                 error: (NSError **)error
{
  if (error)
    *error = nil;
  id provider = [options objectForKey: @"GSAVContentKeyProvider"];
  if ([provider respondsToSelector: @selector(persistableKeyForRequest:
                                                             response: error:)])
    return [provider persistableKeyForRequest: self response: response error: error];
  if (error)
    *error = GSAVMediaError(@"A persistence provider is required", 0);
  return nil;
}

@end
#endif
