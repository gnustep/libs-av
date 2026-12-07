/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVAssetWriterInput_h_GNUSTEP_INCLUDE
#define _AVAssetWriterInput_h_GNUSTEP_INCLUDE

#import <Foundation/NSObject.h>
#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVAssetWriterInput : NSObject

/** Unavailable until a media processing backend is integrated. */
- (id) init;
+ (id) assetWriterInputWithMediaType: (NSString *)mediaType
                    outputSettings: (NSDictionary *)settings;
- (id) initWithMediaType: (NSString *)mediaType
         outputSettings: (NSDictionary *)settings;
@end

#endif

#endif
