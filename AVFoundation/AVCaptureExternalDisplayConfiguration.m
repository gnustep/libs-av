/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVCaptureExternalDisplayConfiguration.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVCaptureExternalDisplayConfiguration
@synthesize displaySize = _displaySize;
@synthesize refreshRate = _refreshRate;

- (id) initWithDisplaySize: (NSSize)size refreshRate: (double)rate
{
  if ((self = [super init]))
    {
      if (!(size.width > 0 && size.height > 0 && rate > 0))
        {
          RELEASE(self);
          return nil;
        }
      _displaySize = size;
      _refreshRate = rate;
    }
  return self;
}

- (NSRect) frameForVideoSize: (NSSize)size
{
  if (!(size.width > 0 && size.height > 0))
    return NSZeroRect;
  double scale
    = MIN(_displaySize.width / size.width, _displaySize.height / size.height);
  return NSMakeRect((_displaySize.width - size.width * scale) / 2,
                    (_displaySize.height - size.height * scale) / 2,
                    size.width * scale, size.height * scale);
}

@end
#endif
