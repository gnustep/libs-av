/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVCaptureMetadataOutput.h>
#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVCaptureMetadataOutput

- (id) init
{
  self = [super init];
  if (self != nil)
    {
      _metadataObjectTypes = [[NSArray alloc] init];
    }
  return self;
}

- (NSArray *) metadataObjectTypes
{
  return _metadataObjectTypes;
}

- (void) setMetadataObjectTypes: (NSArray *)value
{
  ASSIGNCOPY(_metadataObjectTypes, value);
}

- (void) dealloc
{
  RELEASE(_metadataObjectTypes);
  DEALLOC
}

@end

#endif
