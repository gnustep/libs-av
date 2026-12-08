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

/**
 * Initializes a group by copying <var>options</var> and retaining
 * <var>defaultOption</var>. A non-nil default must belong to the group,
 * otherwise NSInvalidArgumentException is raised.
 * <var>allowsEmptySelection</var> specifies whether no selection is
 * permitted.
 */
- (id) initWithOptions: (NSArray *)options
        defaultOption: (AVMediaSelectionOption *)defaultOption
 allowsEmptySelection: (BOOL)allowsEmptySelection;

/**
 * Returns the options supplied when the receiver was created.
 */
- (NSArray *) options;

/**
 * Returns the group's default media selection option, or nil if none is
 * specified.
 */
- (AVMediaSelectionOption *) defaultOption;

/**
 * Returns YES if the group permits having no selected option.
 */
- (BOOL) allowsEmptySelection;

/**
 * Returns the option whose property list equals <var>plist</var>, or nil if
 * no option matches.
 */
- (AVMediaSelectionOption *) mediaSelectionOptionWithPropertyList: (id)plist;

/**
 * Returns the playable options from <var>options</var>, preserving their
 * order.
 */
+ (NSArray *) playableMediaSelectionOptionsFromArray: (NSArray *)options;

/**
 * Returns options from <var>options</var> whose locale equals
 * <var>locale</var>.
 */
+ (NSArray *) mediaSelectionOptionsFromArray: (NSArray *)options
                                withLocale: (NSLocale *)locale;

/**
 * Returns options from <var>options</var> that have every characteristic in
 * <var>characteristics</var>.
 */
+ (NSArray *) mediaSelectionOptionsFromArray: (NSArray *)options
                  withMediaCharacteristics: (NSArray *)characteristics;

/**
 * Returns options from <var>options</var> that have none of the supplied
 * <var>characteristics</var>.
 */
+ (NSArray *) mediaSelectionOptionsFromArray: (NSArray *)options
               withoutMediaCharacteristics: (NSArray *)characteristics;

@end

#endif

#endif
