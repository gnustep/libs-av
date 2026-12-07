/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVMetadataMachineReadableCodeObject.h>
#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVMetadataMachineReadableCodeObject

- (id) init
{
  self = [super init];
  if (self != nil)
    {
      _corners = [[NSArray alloc] init];
    }
  return self;
}

- (NSArray *) corners
{
  return _corners;
}

- (NSString *) stringValue
{
  return _stringValue;
}

- (void) dealloc
{
  RELEASE(_corners);
  RELEASE(_stringValue);
  DEALLOC
}

@end

#endif
