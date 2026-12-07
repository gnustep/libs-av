/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVAssetWriter_h_GNUSTEP_INCLUDE
#define _AVAssetWriter_h_GNUSTEP_INCLUDE

#import <Foundation/NSObject.h>
#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVAssetWriter : NSObject

/** Unavailable until a media processing backend is integrated. */
- (id) init;
+ (id) assetWriterWithURL: (NSURL *)URL fileType: (NSString *)fileType
                   error: (NSError **)error;
- (id) initWithURL: (NSURL *)URL fileType: (NSString *)fileType
             error: (NSError **)error;
@end

#endif

#endif
