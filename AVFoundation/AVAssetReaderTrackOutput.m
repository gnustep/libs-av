/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVAssetReaderTrackOutput.h>
#import <Foundation/Foundation.h>
#import "AVBackendPrivate.h"

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVAssetReaderTrackOutput

- (id) init
{
  RELEASE(self);
  AVRaiseUnsupportedBackend(@"AVAssetReaderTrackOutput (media processing)");
  return nil;
}

+ (id) assetReaderTrackOutputWithTrack: (AVAssetTrack *)track
                       outputSettings: (NSDictionary *)settings
{
  return nil;
}

- (id) initWithTrack: (AVAssetTrack *)track
     outputSettings: (NSDictionary *)settings
{
  RELEASE(self);
  return nil;
}

@end

#endif
