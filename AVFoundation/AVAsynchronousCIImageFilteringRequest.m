/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVAsynchronousCIImageFilteringRequest.h>
#import <AVFoundation/GSAVSampleBuffer.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVAsynchronousCIImageFilteringRequest
@synthesize sourceImage = _sourceImage;
@synthesize resultImage = _resultImage;
@synthesize error = _error;
@synthesize finished = _finished;

- (id) initWithSourceImage: (GSAVSampleBuffer *)image
{
  if ((self = [super init]))
    ASSIGN(_sourceImage, image);
  return self;
}

- (CMTime) compositionTime
{
  return _sourceImage ? [_sourceImage presentationTimeStamp] : kCMTimeInvalid;
}

- (void) finishWithImage: (GSAVSampleBuffer *)image context: (id)context
{
  @synchronized(self)
  {
    if (!_finished && image)
      {
        ASSIGN(_resultImage, image);
        _finished = YES;
      }
  }
}

- (void) finishWithError: (NSError *)error
{
  @synchronized(self)
  {
    if (!_finished && error)
      {
        ASSIGN(_error, error);
        _finished = YES;
      }
  }
}

- (void) dealloc
{
  RELEASE(_sourceImage);
  RELEASE(_resultImage);
  RELEASE(_error);
  DEALLOC
}

@end
#endif
