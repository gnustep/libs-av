/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVSampleBufferRequest_h_GNUSTEP_INCLUDE
#define _AVSampleBufferRequest_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>
#import <AVFoundation/AVTime.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)
@class AVAssetTrack;

@interface AVSampleBufferRequest : NSObject
{
  AVAssetTrack *_track;
  CMTime _startTime;
  NSDictionary *_outputSettings;
}
@property (nonatomic, readonly) AVAssetTrack *track;
@property (nonatomic, assign) CMTime startTime;
@property (nonatomic, copy) NSDictionary *outputSettings;

- (id) initWithTrack: (AVAssetTrack *)track;
@end
#endif
#endif
