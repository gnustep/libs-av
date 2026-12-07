/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVAssetCache.h>
#import "AVAssetCachePrivate.h"
#import <Foundation/NSFileManager.h>
#import <Foundation/NSURL.h>
#import <Foundation/NSDictionary.h>
#import <Foundation/NSValue.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVAssetCache

- (id) _initWithURL: (NSURL *)URL playable: (BOOL)playable
{
  self = [super init];
  if (self != nil)
    {
      ASSIGNCOPY(_URL, URL);
      _playableOffline = playable;
    }
  return self;
}

- (void) dealloc
{
  RELEASE(_URL);
  DEALLOC
}

- (BOOL) isPlayableOffline
{
  NSFileManager *manager;
  NSDictionary *attributes;
  NSString *path;
  BOOL isDirectory;

  if (!_playableOffline || ![_URL isFileURL])
    {
      return NO;
    }

  manager = [NSFileManager defaultManager];
  path = [_URL path];
  isDirectory = NO;
  if (![manager fileExistsAtPath: path isDirectory: &isDirectory]
    || isDirectory || ![manager isReadableFileAtPath: path])
    {
      return NO;
    }
  attributes = [manager fileAttributesAtPath: path traverseLink: YES];
  return [[attributes objectForKey: NSFileType] isEqual: NSFileTypeRegular]
    && [[attributes objectForKey: NSFileSize] unsignedLongLongValue] > 0;
}

- (NSArray *) mediaSelectionOptionsInMediaSelectionGroup:
  (AVMediaSelectionGroup *)mediaSelectionGroup
{
  /* Media selection downloads are not implemented yet.  In particular,
   * local file availability does not imply that alternate media is cached.
   */
  return [NSArray array];
}

@end

#endif
