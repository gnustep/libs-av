/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVAssetWriterInputTaggedPixelBufferGroupAdaptor_h_GNUSTEP_INCLUDE
#define _AVAssetWriterInputTaggedPixelBufferGroupAdaptor_h_GNUSTEP_INCLUDE

#import <Foundation/NSObject.h>
#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVAssetWriterInputTaggedPixelBufferGroupAdaptor : NSObject

/** Unavailable until a media processing backend is integrated. */
- (id) init;
@end

#endif

#endif
