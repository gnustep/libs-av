/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVMutableMetadataItem.h>
#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVMutableMetadataItem

+ (id) metadataItem
{
  return AUTORELEASE([[self alloc] init]);
}

- (void) setKey: (id)value
{
  ASSIGNCOPY(_key, value);
}

- (void) setKeySpace: (NSString *)value
{
  ASSIGNCOPY(_keySpace, value);
}

- (void) setValue: (id)value
{
  ASSIGNCOPY(_value, value);
}

@end

#endif
