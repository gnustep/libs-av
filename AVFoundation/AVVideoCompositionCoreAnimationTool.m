/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVVideoCompositionCoreAnimationTool.h>
#import <AVFoundation/GSAVSampleBuffer.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVVideoCompositionCoreAnimationTool
@synthesize overlay = _overlay;
@synthesize opacity = _opacity;

- (id) init
{
  if ((self = [super init]))
    {
      _opacity = 1;
    }
  return self;
}

- (GSAVSampleBuffer *) compositeFrame: (GSAVSampleBuffer *)frame
{
  if (!_overlay)
    return frame;
  NSData *a = [frame data], *b = [_overlay data];
  if ([frame width] != [_overlay width] || [frame height] != [_overlay height]
      || ![frame width] || [a length] != [b length] ||
      [a length] != (NSUInteger)[frame width] * [frame height] * 3
      || !(_opacity >= 0 && _opacity <= 1))
    return nil;
  NSMutableData *data = [NSMutableData dataWithLength: [a length]];
  unsigned char *out = [data mutableBytes];
  const unsigned char *src = [a bytes], *top = [b bytes];
  for (NSUInteger i = 0; i < [a length]; i++)
    out[i] = src[i] * (1 - _opacity) + top[i] * _opacity + 0.5;
  return [GSAVSampleBuffer sampleBufferWithRGB24Data: data
                                               width: [frame width]
                                              height: [frame height]
                                    presentationTime: [frame presentationTimeStamp]
                                            duration: [frame duration]];
}

- (void) dealloc
{
  RELEASE(_overlay);
  DEALLOC
}

@end
#endif
