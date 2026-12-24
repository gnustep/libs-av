/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVCaptureExternalDisplayConfigurator.h>
#import <AVFoundation/AVCaptureExternalDisplayConfiguration.h>
#import <AVFoundation/GSAVSampleBuffer.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVCaptureExternalDisplayConfigurator
@synthesize availableConfigurations = _availableConfigurations;
@synthesize activeConfiguration = _activeConfiguration;

- (id) initWithConfigurations: (NSArray *)configs
{
  if ((self = [super init]))
    ASSIGNCOPY(_availableConfigurations, configs);
  return self;
}

- (BOOL) applyConfiguration: (AVCaptureExternalDisplayConfiguration *)configuration
{
  if (![_availableConfigurations containsObject: configuration])
    return NO;
  ASSIGN(_activeConfiguration, configuration);
  return YES;
}

- (NSRect) frameForSample: (GSAVSampleBuffer *)sample
{
  return _activeConfiguration
           ? [_activeConfiguration
               frameForVideoSize: NSMakeSize([sample width], [sample height])]
           : NSZeroRect;
}

- (void) dealloc
{
  RELEASE(_availableConfigurations);
  RELEASE(_activeConfiguration);
  DEALLOC
}

@end
#endif
