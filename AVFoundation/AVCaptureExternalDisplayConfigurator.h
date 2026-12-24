/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVCaptureExternalDisplayConfigurator_h_GNUSTEP_INCLUDE
#define _AVCaptureExternalDisplayConfigurator_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)
@class AVCaptureExternalDisplayConfiguration;
@class GSAVSampleBuffer;

@interface AVCaptureExternalDisplayConfigurator : NSObject
{
  NSArray *_availableConfigurations;
  AVCaptureExternalDisplayConfiguration *_activeConfiguration;
}
@property (nonatomic, readonly) NSArray *availableConfigurations;
@property (nonatomic, readonly)
  AVCaptureExternalDisplayConfiguration *activeConfiguration;

- (id) initWithConfigurations: (NSArray *)configs;

- (BOOL) applyConfiguration: (AVCaptureExternalDisplayConfiguration *)configuration;

- (NSRect) frameForSample: (GSAVSampleBuffer *)sample;
@end
#endif
#endif
