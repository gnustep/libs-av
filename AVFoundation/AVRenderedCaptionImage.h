/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVRenderedCaptionImage_h_GNUSTEP_INCLUDE
#define _AVRenderedCaptionImage_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>
#import <AVFoundation/AVTime.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)
@class GSAVSampleBuffer;

@interface AVRenderedCaptionImage : NSObject
{
  NSString *_text;
  GSAVSampleBuffer *_image;
  CMTimeRange _timeRange;
}
@property (nonatomic, readonly) NSString *text;
@property (nonatomic, readonly) GSAVSampleBuffer *image;
@property (nonatomic, readonly) CMTimeRange timeRange;

- (id) initWithText: (NSString *)text timeRange: (CMTimeRange)range;
@end
#endif
#endif
