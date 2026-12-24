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

@class GSAVSampleBuffer, NSTimer;
@interface AVCaptureSession : NSObject
{
  NSMutableArray * _inputs;
  NSMutableArray * _outputs;
  NSUInteger _configurationDepth;
  NSString * _sessionPreset;
  NSTimer *_captureTimer;
  GSAVSampleBuffer *_latestVideoFrame;
  double _captureStart;
}

/**
 * Returns the inputs associated with the receiver.
 */
- (NSArray *) inputs;

/**
 * Returns the outputs associated with the receiver.
 */
- (NSArray *) outputs;

/**
 * Returns YES if <var>input</var> has the appropriate capture class and is
 * not already in the session.
 */
- (BOOL) canAddInput: (AVCaptureInput *)input;

/**
 * Returns YES if <var>output</var> has the appropriate capture class and is
 * not already in the session.
 */
- (BOOL) canAddOutput: (AVCaptureOutput *)output;

/**
 * Adds <var>input</var> to the session. Raises NSInvalidArgumentException
 * for an invalid or duplicate input.
 */
- (void) addInput: (AVCaptureInput *)input;

/**
 * Adds <var>output</var> to the session. Raises NSInvalidArgumentException
 * for an invalid or duplicate output.
 */
- (void) addOutput: (AVCaptureOutput *)output;

/**
 * Removes <var>input</var> from the capture session by identity.
 */
- (void) removeInput: (AVCaptureInput *)input;

/**
 * Removes <var>output</var> from the capture session by identity.
 */
- (void) removeOutput: (AVCaptureOutput *)output;

/**
 * Begins a nested capture configuration transaction.
 */
- (void) beginConfiguration;

/**
 * Ends one capture configuration transaction. Raises
 * NSInternalInconsistencyException if no transaction is in progress.
 */
- (void) commitConfiguration;

/** Screen or audio capture runs on the starting thread's run loop. */
- (BOOL) isRunning;
- (void) startRunning;
- (void) stopRunning;
- (GSAVSampleBuffer *) latestVideoFrame;

/**
 * Returns the stored capture session preset.
 */
- (NSString *) sessionPreset;

/**
 * Returns YES only when <var>preset</var> equals the current session
 * preset.
 */
- (BOOL) canSetSessionPreset: (NSString *)preset;

/**
 * Accepts the current preset unchanged. A different <var>preset</var>
 * raises NSInternalInconsistencyException because preset selection needs a
 * capture backend.
 */
- (void) setSessionPreset: (NSString *)preset;

@end

#endif

#endif
