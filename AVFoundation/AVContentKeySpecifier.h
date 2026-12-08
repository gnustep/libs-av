/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVContentKeySpecifier_h_GNUSTEP_INCLUDE
#define _AVContentKeySpecifier_h_GNUSTEP_INCLUDE

#import <Foundation/NSObject.h>
#import <Foundation/NSDictionary.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVContentKeySpecifier : NSObject
{
  id _identifier;
  NSDictionary * _options;
}

/**
 * Returns an autoreleased key specifier storing <var>identifier</var> and a
 * copy of <var>options</var>.
 */
+ (id) contentKeySpecifierWithIdentifier: (id)identifier
                                options: (NSDictionary *)options;

/**
 * Returns the receiver's identifier.
 */
- (id) identifier;

/**
 * Returns the options supplied when the receiver was created.
 */
- (NSDictionary *) options;

@end

#endif

#endif
