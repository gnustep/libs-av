/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVCaptureSession_h_GNUSTEP_INCLUDE
#define _AVCaptureSession_h_GNUSTEP_INCLUDE

#import <Foundation/NSObject.h>
#import <AVFoundation/AVCaptureInput.h>
#import <AVFoundation/AVCaptureOutput.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVCaptureSession : NSObject
{
  NSMutableArray * _inputs;
  NSMutableArray * _outputs;
  NSUInteger _configurationDepth;
  NSString * _sessionPreset;
}

- (NSArray *) inputs;
- (NSArray *) outputs;
- (BOOL) canAddInput: (AVCaptureInput *)input;
- (BOOL) canAddOutput: (AVCaptureOutput *)output;
- (void) addInput: (AVCaptureInput *)input;
- (void) addOutput: (AVCaptureOutput *)output;
- (void) removeInput: (AVCaptureInput *)input;
- (void) removeOutput: (AVCaptureOutput *)output;
- (void) beginConfiguration;
- (void) commitConfiguration;
- (BOOL) isRunning;
- (void) startRunning;
- (void) stopRunning;
- (NSString *) sessionPreset;
- (BOOL) canSetSessionPreset: (NSString *)preset;
- (void) setSessionPreset: (NSString *)preset;
@end

#endif

#endif
