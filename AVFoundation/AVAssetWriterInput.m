/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVAssetWriterInput.h>
#import <Foundation/Foundation.h>
#import "AVBackendPrivate.h"

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVAssetWriterInput

- (id) init
{
  RELEASE(self);
  AVRaiseUnsupportedBackend(@"AVAssetWriterInput (media processing)");
  return nil;
}

+ (id) assetWriterInputWithMediaType: (NSString *)mediaType
                    outputSettings: (NSDictionary *)settings
{
  return nil;
}

- (id) initWithMediaType: (NSString *)mediaType
         outputSettings: (NSDictionary *)settings
{
  RELEASE(self);
  return nil;
}

@end

#endif
