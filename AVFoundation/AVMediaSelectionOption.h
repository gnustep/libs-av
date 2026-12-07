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

- (id) initWithMediaType: (NSString *)mediaType
             languageTag: (NSString *)languageTag
             displayName: (NSString *)displayName
                playable: (BOOL)playable
    mediaCharacteristics: (NSArray *)characteristics;
- (NSString *) mediaType;
- (NSString *) extendedLanguageTag;
- (NSString *) displayName;
- (NSString *) displayNameWithLocale: (NSLocale *)locale;
- (NSLocale *) locale;
- (BOOL) isPlayable;
- (BOOL) hasMediaCharacteristic: (NSString *)characteristic;
- (NSArray *) mediaSubTypes;
- (NSArray *) commonMetadata;
- (NSArray *) availableMetadataFormats;
- (NSArray *) metadataForFormat: (NSString *)format;
- (id) propertyList;
@end

#endif

#endif
