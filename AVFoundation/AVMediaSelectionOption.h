/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVMediaSelectionOption_h_GNUSTEP_INCLUDE
#define _AVMediaSelectionOption_h_GNUSTEP_INCLUDE

#import <Foundation/NSObject.h>
#import <Foundation/NSArray.h>
#import <Foundation/NSLocale.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVMediaSelectionOption : NSObject <NSCopying>
{
  NSString * _mediaType;
  NSString * _extendedLanguageTag;
  NSString * _displayName;
  NSArray * _mediaCharacteristics;
  BOOL _playable;
}

/**
 * Initializes a media selection option with its media type, language tag,
 * display name, playability flag, and media characteristics, copying the
 * supplied objects.
 */
- (id) initWithMediaType: (NSString *)mediaType
             languageTag: (NSString *)languageTag
             displayName: (NSString *)displayName
                playable: (BOOL)playable
    mediaCharacteristics: (NSArray *)characteristics;

/**
 * Returns the media type identifier, such as AVMediaTypeAudio.
 */
- (NSString *) mediaType;

/**
 * Returns the option's extended language tag, or nil if unspecified.
 */
- (NSString *) extendedLanguageTag;

/**
 * Returns the display name of the receiver.
 */
- (NSString *) displayName;

/**
 * Returns the language's display name in <var>locale</var>, falling back to
 * the stored display name if localization is unavailable.
 */
- (NSString *) displayNameWithLocale: (NSLocale *)locale;

/**
 * Returns the locale derived from the language tag, or nil if no tag was
 * supplied.
 */
- (NSLocale *) locale;

/**
 * Returns the playability flag supplied at initialization.
 */
- (BOOL) isPlayable;

/**
 * Returns YES if this option includes <var>characteristic</var>.
 */
- (BOOL) hasMediaCharacteristic: (NSString *)characteristic;

/**
 * Returns the media subtype identifiers. This implementation returns an
 * empty array.
 */
- (NSArray *) mediaSubTypes;

/**
 * Returns an empty array; option metadata is not populated by this
 * implementation.
 */
- (NSArray *) commonMetadata;

/**
 * Returns the available metadata format identifiers. This implementation
 * returns an empty array.
 */
- (NSArray *) availableMetadataFormats;

/**
 * Returns metadata for <var>format</var>. This implementation returns an
 * empty array.
 */
- (NSArray *) metadataForFormat: (NSString *)format;

/**
 * Returns a property list describing this option for later matching within
 * a media selection group.
 */
- (id) propertyList;

@end

#endif

#endif
