/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVCapturePhoto.h>
#import <AVFoundation/AVCapturePhotoSettings.h>
#import <AVFoundation/AVCaptureResolvedPhotoSettings.h>
#import <AVFoundation/GSAVSampleBuffer.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVCapturePhoto
@synthesize pixelBuffer = _pixelBuffer;
@synthesize resolvedSettings = _resolvedSettings;

- (id) initWithSampleBuffer: (GSAVSampleBuffer *)sample
                  settings: (AVCapturePhotoSettings *)settings
{
  if ((self = [super init]))
    {
      if (![sample width] || [sample isCompressed]
          || ![[sample formatName] isEqual: @"rgb24"])
        {
          RELEASE(self);
          return nil;
        }
      ASSIGN(_pixelBuffer, sample);
      _resolvedSettings =
        [[AVCaptureResolvedPhotoSettings alloc] initWithSettings: settings
                                                    sampleBuffer: sample];
    }
  return self;
}

- (NSDictionary *) metadata
{
  return [_resolvedSettings metadata];
}

- (CMTime) timestamp
{
  return _pixelBuffer ? [_pixelBuffer presentationTimeStamp] : kCMTimeInvalid;
}

- (NSData *) fileDataRepresentation
{
  if (!_pixelBuffer)
    return nil;
  NSString *header =
    [NSString stringWithFormat: @"P6\n%d %d\n255\n", [_pixelBuffer width],
                               [_pixelBuffer height]];
  NSMutableData *data =
    [NSMutableData dataWithData: [header dataUsingEncoding: NSASCIIStringEncoding]];
  [data appendData: [_pixelBuffer data]];
  return data;
}

- (void) dealloc
{
  RELEASE(_pixelBuffer);
  RELEASE(_resolvedSettings);
  DEALLOC
}

@end
#endif
