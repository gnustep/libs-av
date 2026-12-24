/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVExternalStorageDevice.h>
#import "GSAVMediaBackendPrivate.h"

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVExternalStorageDevice
@synthesize rootURL = _rootURL;

- (id) initWithRootURL: (NSURL *)url
{
  if ((self = [super init]))
    {
      BOOL directory = NO;
      if (![url isFileURL]
          || ![[NSFileManager defaultManager] fileExistsAtPath: [url path]
                                                   isDirectory:&directory]
          || !directory)
        {
          RELEASE(self);
          return nil;
        }
      ASSIGNCOPY(_rootURL, url);
    }
  return self;
}

- (NSString *) displayName
{
  return [_rootURL lastPathComponent];
}

- (BOOL) isConnected
{
  return _rootURL &&
         [[NSFileManager defaultManager] fileExistsAtPath: [_rootURL path]];
}

- (long long) freeSize
{
  return [[[[NSFileManager defaultManager]
    attributesOfFileSystemForPath: [_rootURL path]
                            error: NULL] objectForKey: NSFileSystemFreeSize]
    longLongValue];
}

- (NSArray *) nextAvailableURLsWithPathExtensions: (NSArray *)extensions
                                           error: (NSError **)error
{
  if (error)
    *error = nil;
  NSMutableArray *urls = [NSMutableArray array];
  for (NSString *ext in extensions)
    {
      if (![self isConnected] || ![ext length] ||
          [ext rangeOfString: @"/"].location != NSNotFound)
        {
          if (error)
            *error = GSAVMediaError(@"Invalid volume or extension", 0);
          return nil;
        }
      NSString *name = [[[NSProcessInfo processInfo] globallyUniqueString]
        stringByAppendingPathExtension: ext];
      [urls addObject: [_rootURL URLByAppendingPathComponent: name]];
    }
  return urls;
}

- (void) dealloc
{
  RELEASE(_rootURL);
  DEALLOC
}

@end
#endif
