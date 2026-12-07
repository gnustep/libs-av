/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVAssetImageGenerator.h>
#import <Foundation/Foundation.h>
#import "AVBackendPrivate.h"

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVAssetImageGenerator

- (id) init
{
  RELEASE(self);
  AVRaiseUnsupportedBackend(@"AVAssetImageGenerator (media processing)");
  return nil;
}

+ (id) assetImageGeneratorWithAsset: (AVAsset *)asset
{
  return nil;
}

- (id) initWithAsset: (AVAsset *)asset
{
  RELEASE(self);
  return nil;
}

@end

#endif
