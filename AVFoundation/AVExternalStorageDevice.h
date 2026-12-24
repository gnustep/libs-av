/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVExternalStorageDevice_h_GNUSTEP_INCLUDE
#define _AVExternalStorageDevice_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVExternalStorageDevice : NSObject
{
  NSURL *_rootURL;
}
@property (nonatomic, readonly) NSURL *rootURL;

- (id) initWithRootURL: (NSURL *)url;

- (NSString *) displayName;

- (BOOL) isConnected;

- (long long) freeSize;

- (NSArray *) nextAvailableURLsWithPathExtensions: (NSArray *)extensions
                                           error: (NSError **)error;
@end
#endif
#endif
