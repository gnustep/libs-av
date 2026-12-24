/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVAssetWriterInputPixelBufferAdaptor.h>
#import <AVFoundation/AVAssetWriterInput.h>
#import <AVFoundation/GSAVSampleBuffer.h>
#import <AVFoundation/AVMediaFormat.h>
#import <AVFoundation/GSAVMediaSettings.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVAssetWriterInputPixelBufferAdaptor
@synthesize assetWriterInput = _assetWriterInput;
@synthesize sourcePixelBufferAttributes = _sourcePixelBufferAttributes;

+ (id) assetWriterInputPixelBufferAdaptorWithAssetWriterInput:
        (AVAssetWriterInput *)input
                                 sourcePixelBufferAttributes:
                                   (NSDictionary *)attributes
{
  return AUTORELEASE([[self alloc] initWithAssetWriterInput: input
                                sourcePixelBufferAttributes: attributes]);
}

- (id) initWithAssetWriterInput: (AVAssetWriterInput *)input
   sourcePixelBufferAttributes: (NSDictionary *)attributes
{
  if ((self = [super init]))
    {
      if (![[input mediaType] isEqual: AVMediaTypeVideo])
        {
          RELEASE(self);
          return nil;
        }
      ASSIGN(_assetWriterInput, input);
      ASSIGNCOPY(_sourcePixelBufferAttributes, attributes);
    }
  return self;
}

- (BOOL) appendPixelBuffer: (GSAVSampleBuffer *)sample
     withPresentationTime: (CMTime)time
{
  if (!AVTimeIsNumeric(time) || [sample isCompressed]
      || ![[sample mediaType] isEqual: AVMediaTypeVideo])
    return NO;
  NSNumber *width = [_sourcePixelBufferAttributes objectForKey: AVVideoWidthKey];
  NSNumber *height = [_sourcePixelBufferAttributes objectForKey: AVVideoHeightKey];
  NSString *format = [_sourcePixelBufferAttributes objectForKey: GSAVPixelFormatKey];
  if ((width && [width intValue] != [sample width])
      || (height && [height intValue] != [sample height])
      || (format && ![format isEqual: [sample formatName]])) return NO;
  if (CMTimeGetSeconds(time) != CMTimeGetSeconds([sample presentationTimeStamp]))
    sample = [GSAVSampleBuffer sampleBufferWithRGB24Data: [sample data]
                                                   width: [sample width]
                                                  height: [sample height]
                                        presentationTime: time
                                                duration: [sample duration]];
  return sample && [_assetWriterInput appendSampleBuffer: sample];
}

- (void) dealloc
{
  RELEASE(_assetWriterInput);
  RELEASE(_sourcePixelBufferAttributes);
  DEALLOC
}

@end
#endif
