/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVContentKeyResponse_h_GNUSTEP_INCLUDE
#define _AVContentKeyResponse_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)
/** Opaque response for delivery to a provider. No DRM validation. */

@interface AVContentKeyResponse : NSObject
{
  NSData *_data;
}
@property (nonatomic, readonly) NSData *data;

+ (id) contentKeyResponseWithFairPlayStreamingKeyResponseData: (NSData *)data;
@end
#endif
#endif
