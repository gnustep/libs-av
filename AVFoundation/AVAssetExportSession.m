/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVAssetExportSession.h>
#import <Foundation/Foundation.h>
#import "AVBackendPrivate.h"

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVAssetExportSession

- (id) init
{
  RELEASE(self);
  AVRaiseUnsupportedBackend(@"AVAssetExportSession (media processing)");
  return nil;
}

+ (NSArray *) allExportPresets
{
  return [NSArray array];
}

+ (NSArray *) exportPresetsCompatibleWithAsset: (AVAsset *)asset
{
  return [NSArray array];
}

- (id) initWithAsset: (AVAsset *)asset presetName: (NSString *)preset
{
  RELEASE(self);
  return nil;
}

@end

#endif
