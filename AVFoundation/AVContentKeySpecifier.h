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

+ (id) contentKeySpecifierWithIdentifier: (id)identifier
                                options: (NSDictionary *)options;
- (id) identifier;
- (NSDictionary *) options;

@end

#endif

#endif
