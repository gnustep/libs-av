/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVCaptureDeviceFormat_h_GNUSTEP_INCLUDE
#define _AVCaptureDeviceFormat_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)
@class GSAVSampleBuffer;

@interface AVCaptureDeviceFormat : NSObject
{
  NSString *_mediaType;
  NSString *_formatDescription;
  NSSize _dimensions;
  int _sampleRate;
  int _channelCount;
}
@property (nonatomic, readonly) NSString *mediaType;
@property (nonatomic, readonly) NSString *formatDescription;
@property (nonatomic, readonly) NSSize dimensions;
@property (nonatomic, readonly) int sampleRate;
@property (nonatomic, readonly) int channelCount;

- (id) initWithSampleBuffer: (GSAVSampleBuffer *)sample;
@end
#endif
#endif
