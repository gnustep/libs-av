/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVMediaDataStorage_h_GNUSTEP_INCLUDE
#define _AVMediaDataStorage_h_GNUSTEP_INCLUDE

#import <Foundation/NSObject.h>
#import <Foundation/NSURL.h>
#import <Foundation/NSDictionary.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVMediaDataStorage : NSObject
{
  NSURL * _URL;
}

/**
 * Initializes a media storage descriptor with a copy of <var>URL</var>. The
 * <var>options</var> argument is currently ignored; this method does not
 * open the file.
 */
- (id) initWithURL: (NSURL *)URL options: (NSDictionary *)options;

/**
 * Returns the source URL.
 */
- (NSURL *) URL;

@end

#endif

#endif
