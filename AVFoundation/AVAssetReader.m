/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVAssetReader.h>
#import <Foundation/Foundation.h>
#import "AVBackendPrivate.h"

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVAssetReader

- (id) init
{
  RELEASE(self);
  AVRaiseUnsupportedBackend(@"AVAssetReader (media processing)");
  return nil;
}

+ (id) assetReaderWithAsset: (AVAsset *)asset error: (NSError **)error
{
  if (error != NULL) *error = AVUnsupportedBackendError(@"AVAssetReader");
  return nil;
}

- (id) initWithAsset: (AVAsset *)asset error: (NSError **)error
{
  if (error != NULL) *error = AVUnsupportedBackendError(@"AVAssetReader");
  RELEASE(self);
  return nil;
}

@end

#endif
