/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVVideoOutputSpecification.h>
#import <AVFoundation/AVAssetReaderTrackOutput.h>
#import <AVFoundation/AVAssetTrack.h>
#import <AVFoundation/AVMediaFormat.h>
#import <AVFoundation/GSAVMediaSettings.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVVideoOutputSpecification
@synthesize pixelBufferAttributes = _pixelBufferAttributes;

- (id) initWithPixelBufferAttributes: (NSDictionary *)attributes
{
  if ((self = [super init]))
    {
      NSString *format = [attributes objectForKey: GSAVPixelFormatKey];
      if (format && ![format isEqual: @"rgb24"] && ![format isEqual: @"bgra"])
        {
          RELEASE(self);
          return nil;
        }
      ASSIGNCOPY(_pixelBufferAttributes, attributes);
    }
  return self;
}

- (AVAssetReaderTrackOutput *) outputForTrack: (AVAssetTrack *)track
{
  if (![[track mediaType] isEqual: AVMediaTypeVideo])
    return nil;
  return [AVAssetReaderTrackOutput
    assetReaderTrackOutputWithTrack: track
                     outputSettings: _pixelBufferAttributes
                                      ?: [NSDictionary dictionary]];
}

- (void) dealloc
{
  RELEASE(_pixelBufferAttributes);
  DEALLOC
}

@end
#endif
