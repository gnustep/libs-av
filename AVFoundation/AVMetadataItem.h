/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVMetadataItem_h_GNUSTEP_INCLUDE
#define _AVMetadataItem_h_GNUSTEP_INCLUDE

#import <Foundation/NSObject.h>
#import <Foundation/NSString.h>
#import <Foundation/NSValue.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVMetadataItem : NSObject
{
  id _key;
  NSString *_keySpace;
  id _value;
}

/**
 * Initializes a metadata item with <var>key</var>, its <var>keySpace</var>,
 * and <var>value</var>.
 */
- (id) initWithKey: (id)key keySpace: (NSString *)keySpace value: (id)value;

/**
 * Returns the metadata key.
 */
- (id) key;

/**
 * Returns the namespace that defines the metadata key.
 */
- (NSString *) keySpace;

/**
 * Returns the metadata value.
 */
- (id) value;

/**
 * Returns the result of sending stringValue to the value when supported;
 * otherwise returns its description.
 */
- (NSString *) stringValue;

/**
 * Returns the value if it is an NSNumber, or nil otherwise. Does not parse
 * numeric strings.
 */
- (NSNumber *) numberValue;

@end

#endif

#endif
