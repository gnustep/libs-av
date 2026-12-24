/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVCaptureResolvedPhotoSettings.h>
#import <AVFoundation/AVCapturePhotoSettings.h>
#import <AVFoundation/GSAVSampleBuffer.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVCaptureResolvedPhotoSettings
@synthesize uniqueID = _uniqueID;
@synthesize photoDimensions = _photoDimensions;
@synthesize metadata = _metadata;

- (id) initWithSettings: (AVCapturePhotoSettings *)settings
          sampleBuffer: (GSAVSampleBuffer *)sample
{
  if ((self = [super init]))
    {
      static long long nextID;
      @synchronized([AVCaptureResolvedPhotoSettings class])
      {
        _uniqueID = ++nextID;
      }
      _photoDimensions = NSMakeSize([sample width], [sample height]);
      ASSIGNCOPY(_metadata, [settings metadata]);
    }
  return self;
}

- (void) dealloc
{
  RELEASE(_metadata);
  DEALLOC
}

@end
#endif
