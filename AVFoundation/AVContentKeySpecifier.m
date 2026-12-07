/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVContentKeySpecifier.h>
#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVContentKeySpecifier

- (id) identifier
{
  return _identifier;
}

- (NSDictionary *) options
{
  return _options;
}

- (void) dealloc
{
  RELEASE(_identifier);
  RELEASE(_options);
  DEALLOC
}

+ (id) contentKeySpecifierWithIdentifier: (id)identifier
                                options: (NSDictionary *)options
{
  AVContentKeySpecifier *specifier;

  specifier = AUTORELEASE([[self alloc] init]);
  ASSIGNCOPY(specifier->_identifier, identifier);
  ASSIGNCOPY(specifier->_options, options);
  return specifier;
}

@end

#endif
