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

/**
 * Returns the configured asset variant qualifiers.
 */
- (NSArray *) variantQualifiers;

/**
 * Sets the asset variant qualifiers to <var>qualifiers</var>.
 */
- (void) setVariantQualifiers: (NSArray *)qualifiers;

/**
 * Returns the configured media selections.
 */
- (NSArray *) mediaSelections;

/**
 * Sets the media selections to <var>selections</var>.
 */
- (void) setMediaSelections: (NSArray *)selections;

@end

#endif

#endif
