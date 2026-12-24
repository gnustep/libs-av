/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVPersistableContentKeyRequest_h_GNUSTEP_INCLUDE
#define _AVPersistableContentKeyRequest_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>
#import <AVFoundation/AVContentKeyRequest.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)
@protocol GSAVContentKeyProvider

- (NSData *) persistableKeyForRequest: (AVContentKeyRequest *)request
                            response: (NSData *)response
                               error: (NSError **)error;
@end

@interface AVPersistableContentKeyRequest : AVContentKeyRequest

- (NSData *) persistableContentKeyFromKeyVendorResponse: (NSData *)response
                                               options: (NSDictionary *)options
                                                 error: (NSError **)error;
@end
#endif
#endif
