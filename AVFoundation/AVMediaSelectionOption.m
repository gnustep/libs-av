/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVMediaSelectionOption.h>
#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVMediaSelectionOption

- (id) initWithMediaType: (NSString *)mediaType
             languageTag: (NSString *)languageTag
             displayName: (NSString *)displayName
                playable: (BOOL)playable
    mediaCharacteristics: (NSArray *)characteristics
{
  self = [super init];
  if (self != nil)
    {
      ASSIGNCOPY(_mediaType, mediaType);
      ASSIGNCOPY(_extendedLanguageTag, languageTag);
      ASSIGNCOPY(_displayName, displayName);
      ASSIGNCOPY(_mediaCharacteristics, characteristics);
      _playable = playable;
    }
  return self;
}

- (NSString *) mediaType
{
  return _mediaType;
}

- (NSString *) extendedLanguageTag
{
  return _extendedLanguageTag;
}

- (NSString *) displayName
{
  return _displayName;
}

- (BOOL) isPlayable
{
  return _playable;
}

- (void) dealloc
{
  RELEASE(_mediaType);
  RELEASE(_extendedLanguageTag);
  RELEASE(_displayName);
  RELEASE(_mediaCharacteristics);
  DEALLOC
}

- (BOOL) hasMediaCharacteristic: (NSString *)characteristic
{
  return [_mediaCharacteristics containsObject: characteristic];
}

- (NSLocale *) locale
{
  return _extendedLanguageTag == nil ? nil
    : AUTORELEASE([[NSLocale alloc] initWithLocaleIdentifier:
        _extendedLanguageTag]);
}

- (NSString *) displayNameWithLocale: (NSLocale *)locale
{
  NSString *name;

  name = [locale displayNameForKey: NSLocaleIdentifier
                           value: _extendedLanguageTag];
  return name == nil ? _displayName : name;
}

- (NSArray *) mediaSubTypes
{
  return [NSArray array];
}

- (NSArray *) commonMetadata
{
  return [NSArray array];
}

- (NSArray *) availableMetadataFormats
{
  return [NSArray array];
}

- (NSArray *) metadataForFormat: (NSString *)format
{
  return [NSArray array];
}

- (id) propertyList
{
  NSMutableDictionary *plist;

  plist = [NSMutableDictionary dictionary];
  if (_mediaType != nil) [plist setObject: _mediaType forKey: @"mediaType"];
  if (_extendedLanguageTag != nil)
    [plist setObject: _extendedLanguageTag forKey: @"languageTag"];
  if (_displayName != nil)
    [plist setObject: _displayName forKey: @"displayName"];
  if (_mediaCharacteristics != nil)
    [plist setObject: _mediaCharacteristics forKey: @"characteristics"];
  [plist setObject: [NSNumber numberWithBool: _playable] forKey: @"playable"];
  return AUTORELEASE([plist copy]);
}

- (id) copyWithZone: (NSZone *)zone
{
  return RETAIN(self);
}

@end

#endif
