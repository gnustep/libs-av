/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVMediaSelectionGroup_h_GNUSTEP_INCLUDE
#define _AVMediaSelectionGroup_h_GNUSTEP_INCLUDE

#import <Foundation/NSObject.h>
#import <AVFoundation/AVMediaSelectionOption.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVMediaSelectionGroup : NSObject <NSCopying>
{
  NSArray * _options;
  AVMediaSelectionOption * _defaultOption;
  BOOL _allowsEmptySelection;
}

- (id) initWithOptions: (NSArray *)options
        defaultOption: (AVMediaSelectionOption *)defaultOption
 allowsEmptySelection: (BOOL)allowsEmptySelection;
- (NSArray *) options;
- (AVMediaSelectionOption *) defaultOption;
- (BOOL) allowsEmptySelection;
- (AVMediaSelectionOption *) mediaSelectionOptionWithPropertyList: (id)plist;
+ (NSArray *) playableMediaSelectionOptionsFromArray: (NSArray *)options;
+ (NSArray *) mediaSelectionOptionsFromArray: (NSArray *)options
                                withLocale: (NSLocale *)locale;
+ (NSArray *) mediaSelectionOptionsFromArray: (NSArray *)options
                  withMediaCharacteristics: (NSArray *)characteristics;
+ (NSArray *) mediaSelectionOptionsFromArray: (NSArray *)options
               withoutMediaCharacteristics: (NSArray *)characteristics;
@end

#endif

#endif
