/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVAssetDownloadContentConfiguration_h_GNUSTEP_INCLUDE
#define _AVAssetDownloadContentConfiguration_h_GNUSTEP_INCLUDE

#import <Foundation/NSObject.h>
#import <Foundation/NSArray.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVAssetDownloadContentConfiguration : NSObject <NSCopying>
{
@private
  NSArray *_variantQualifiers;
  NSArray *_mediaSelections;
}

- (NSArray *) variantQualifiers;
- (void) setVariantQualifiers: (NSArray *)qualifiers;
- (NSArray *) mediaSelections;
- (void) setMediaSelections: (NSArray *)selections;

@end

#endif

#endif
