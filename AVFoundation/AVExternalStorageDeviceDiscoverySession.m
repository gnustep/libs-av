/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVExternalStorageDeviceDiscoverySession.h>
#import <AVFoundation/AVExternalStorageDevice.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVExternalStorageDeviceDiscoverySession
@synthesize roots = _roots;

- (id) init
{
  if ((self = [super init]))
    {
      _roots = [[NSArray alloc]
        initWithObjects: @"/Volumes", @"/media",
                        [@"/run/media"
                          stringByAppendingPathComponent: NSUserName()],
                        nil];
    }
  return self;
}

+ (id) sharedSession
{
  static id instance = nil;
  @synchronized(self)
  {
    if (!instance)
      instance = [self new];
  }
  return instance;
}

- (id) initWithRoots: (NSArray *)roots
{
  if ((self = [super init]))
    ASSIGNCOPY(_roots, roots);
  return self;
}

- (NSArray *) externalStorageDevices
{
  NSMutableArray *devices = [NSMutableArray array];
  for (NSString *path in _roots)
    {
      for (NSString *name in
           [[NSFileManager defaultManager] contentsOfDirectoryAtPath: path
                                                               error: NULL])
        {
          NSURL *url =
            [NSURL fileURLWithPath: [path stringByAppendingPathComponent: name]];
          AVExternalStorageDevice *d
            = AUTORELEASE([[AVExternalStorageDevice alloc] initWithRootURL: url]);
          if (d)
            [devices addObject: d];
        }
    }
  return devices;
}

- (void) dealloc
{
  RELEASE(_roots);
  DEALLOC
}

@end
#endif
