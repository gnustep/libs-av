/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVCaptureSession.h>
#import <Foundation/Foundation.h>
#import "AVBackendPrivate.h"

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVCaptureSession

- (id) init
{
  self = [super init];
  if (self != nil)
    {
      _inputs = [[NSMutableArray alloc] init];
      _outputs = [[NSMutableArray alloc] init];
      _sessionPreset = [@"AVCaptureSessionPresetHigh" copy];
    }
  return self;
}

- (void) dealloc
{
  RELEASE(_inputs);
  RELEASE(_outputs);
  RELEASE(_sessionPreset);
  DEALLOC
}

- (NSArray *) inputs
{
  return AUTORELEASE([_inputs copy]);
}

- (BOOL) canAddInput: (AVCaptureInput *)value
{
  return [value isKindOfClass: [AVCaptureInput class]]
    && ![_inputs containsObject: value];
}

- (void) addInput: (AVCaptureInput *)value
{
  if (![self canAddInput: value])
    {
      [NSException raise: NSInvalidArgumentException
                  format: @"Invalid or duplicate capture input"];
    }
  [_inputs addObject: value];
}

- (void) removeInput: (AVCaptureInput *)value
{
  [_inputs removeObjectIdenticalTo: value];
}

- (NSArray *) outputs
{
  return AUTORELEASE([_outputs copy]);
}

- (BOOL) canAddOutput: (AVCaptureOutput *)value
{
  return [value isKindOfClass: [AVCaptureOutput class]]
    && ![_outputs containsObject: value];
}

- (void) addOutput: (AVCaptureOutput *)value
{
  if (![self canAddOutput: value])
    {
      [NSException raise: NSInvalidArgumentException
                  format: @"Invalid or duplicate capture output"];
    }
  [_outputs addObject: value];
}

- (void) removeOutput: (AVCaptureOutput *)value
{
  [_outputs removeObjectIdenticalTo: value];
}

- (void) beginConfiguration
{
  ++_configurationDepth;
}

- (void) commitConfiguration
{
  if (_configurationDepth == 0)
    {
      [NSException raise: NSInternalInconsistencyException
                  format: @"No capture configuration is in progress"];
    }
  --_configurationDepth;
}

- (BOOL) isRunning
{
  return NO;
}

- (void) startRunning
{
  AVRaiseUnsupportedBackend(@"Capture session start");
}

- (void) stopRunning
{
  /* No capture provider is active. */
}

- (NSString *) sessionPreset
{
  return _sessionPreset;
}

- (BOOL) canSetSessionPreset: (NSString *)preset
{
  return [preset isEqual: _sessionPreset];
}

- (void) setSessionPreset: (NSString *)preset
{
  if (![self canSetSessionPreset: preset])
    AVRaiseUnsupportedBackend(@"Capture preset selection");
}

@end

#endif
