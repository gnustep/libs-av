/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVMediaSelectionGroup.h>
#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVMediaSelectionGroup

- (id) init
{
  self = [super init];
  if (self != nil)
    {
      _options = [[NSArray alloc] init];
    }
  return self;
}

- (id) initWithOptions: (NSArray *)options
        defaultOption: (AVMediaSelectionOption *)defaultOption
 allowsEmptySelection: (BOOL)allowsEmptySelection
{
  self = [self init];
  if (self != nil)
    {
      if (defaultOption != nil && ![options containsObject: defaultOption])
        {
          RELEASE(self);
          [NSException raise: NSInvalidArgumentException
                      format: @"Default option must belong to the group"];
          return nil;
        }
      ASSIGNCOPY(_options, options);
      ASSIGN(_defaultOption, defaultOption);
      _allowsEmptySelection = allowsEmptySelection;
    }
  return self;
}

- (NSArray *) options
{
  return _options;
}

- (AVMediaSelectionOption *) defaultOption
{
  return _defaultOption;
}

- (BOOL) allowsEmptySelection
{
  return _allowsEmptySelection;
}

- (void) dealloc
{
  RELEASE(_options);
  RELEASE(_defaultOption);
  DEALLOC
}

- (id) copyWithZone: (NSZone *)zone
{
  return RETAIN(self);
}

- (AVMediaSelectionOption *) mediaSelectionOptionWithPropertyList: (id)plist
{
  NSEnumerator *enumerator = [_options objectEnumerator];
  AVMediaSelectionOption *option;

  while ((option = [enumerator nextObject]) != nil)
    {
      if ([[option propertyList] isEqual: plist]) return option;
    }
  return nil;
}

+ (NSArray *) playableMediaSelectionOptionsFromArray: (NSArray *)options
{
  NSMutableArray *result = [NSMutableArray array];
  NSEnumerator *enumerator = [options objectEnumerator];
  AVMediaSelectionOption *option;

  while ((option = [enumerator nextObject]) != nil)
    {
      if ([option isPlayable]) [result addObject: option];
    }
  return AUTORELEASE([result copy]);
}

+ (NSArray *) mediaSelectionOptionsFromArray: (NSArray *)options
                                withLocale: (NSLocale *)locale
{
  NSMutableArray *result = [NSMutableArray array];
  NSEnumerator *enumerator = [options objectEnumerator];
  AVMediaSelectionOption *option;

  while ((option = [enumerator nextObject]) != nil)
    {
      if ([[option locale] isEqual: locale]) [result addObject: option];
    }
  return AUTORELEASE([result copy]);
}

+ (NSArray *) mediaSelectionOptionsFromArray: (NSArray *)options
                  withMediaCharacteristics: (NSArray *)characteristics
{
  NSMutableArray *result = [NSMutableArray array];
  NSEnumerator *enumerator = [options objectEnumerator];
  AVMediaSelectionOption *option;

  while ((option = [enumerator nextObject]) != nil)
    {
      NSEnumerator *names = [characteristics objectEnumerator];
      NSString *name;
      BOOL matches = YES;

      while ((name = [names nextObject]) != nil)
        {
          if (![option hasMediaCharacteristic: name])
            {
              matches = NO;
              break;
            }
        }
      if (matches) [result addObject: option];
    }
  return AUTORELEASE([result copy]);
}

+ (NSArray *) mediaSelectionOptionsFromArray: (NSArray *)options
                  withoutMediaCharacteristics: (NSArray *)characteristics
{
  NSMutableArray *result = [NSMutableArray array];
  NSEnumerator *enumerator = [options objectEnumerator];
  AVMediaSelectionOption *option;

  while ((option = [enumerator nextObject]) != nil)
    {
      NSEnumerator *names = [characteristics objectEnumerator];
      NSString *name;
      BOOL matches = YES;

      while ((name = [names nextObject]) != nil)
        {
          if ([option hasMediaCharacteristic: name])
            {
              matches = NO;
              break;
            }
        }
      if (matches) [result addObject: option];
    }
  return AUTORELEASE([result copy]);
}

@end

#endif
