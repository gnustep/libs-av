/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVAssetWriter.h>
#import <Foundation/Foundation.h>
#import "AVBackendPrivate.h"

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVAssetWriter

- (id) init
{
  RELEASE(self);
  AVRaiseUnsupportedBackend(@"AVAssetWriter (media processing)");
  return nil;
}

+ (id) assetWriterWithURL: (NSURL *)URL fileType: (NSString *)fileType
                   error: (NSError **)error
{
  if (error != NULL) *error = AVUnsupportedBackendError(@"AVAssetWriter");
  return nil;
}

- (id) initWithURL: (NSURL *)URL fileType: (NSString *)fileType
             error: (NSError **)error
{
  if (error != NULL) *error = AVUnsupportedBackendError(@"AVAssetWriter");
  RELEASE(self);
  return nil;
}

@end

#endif
