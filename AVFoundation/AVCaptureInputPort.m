/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVCaptureInputPort.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVCaptureInputPort
@synthesize mediaType = _mediaType;
@synthesize enabled = _enabled;

- (id) initWithMediaType: (NSString *)mediaType
{
  if ((self = [super init]))
    {
      ASSIGNCOPY(_mediaType, mediaType);
      _enabled = YES;
    }
  return self;
}

- (BOOL) isEnabled
{
  return _enabled;
}

- (void) dealloc
{
  RELEASE(_mediaType);
  DEALLOC
}

@end
#endif
