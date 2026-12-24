/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import "GSAVRunLoopTimer.h"
#import <AVFoundation/AVCaptureSession.h>
#import <Foundation/Foundation.h>
#import "AVBackendPrivate.h"

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

#import "AVCaptureScreenInput.h"
#import "AVCaptureAudioDataOutput.h"
#import "AVCaptureVideoDataOutput.h"
#import "AVCapturePhotoOutput.h"
#import "AVCaptureFileOutput.h"
#import "AVCaptureConnection.h"
#import "AVMediaFormat.h"

#import "AVCaptureDeviceInput.h"
#import "AVCaptureAudioPreviewOutput.h"
#import "GSAVSampleBuffer.h"

@interface AVCaptureDeviceInput (Session)
- (BOOL) _startCapture;
- (GSAVSampleBuffer *) _copyAudioSample;
- (void) _stopCapture;
@end

@interface AVCaptureOutput (Session)
- (void) _setCapturePorts: (NSArray *)ports;
@end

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
  [self stopRunning];
  RELEASE(_latestVideoFrame);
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
  if (_captureTimer) [NSException raise: NSInternalInconsistencyException
    format: @"Stop capture before changing connections"];
  if (![self canAddInput: value])
    {
      [NSException raise: NSInvalidArgumentException
                  format: @"Invalid or duplicate capture input"];
    }
  [_inputs addObject: value];
}

- (void) removeInput: (AVCaptureInput *)value
{
  if (_captureTimer) [NSException raise: NSInternalInconsistencyException
    format: @"Stop capture before changing connections"];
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
  if (_captureTimer) [NSException raise: NSInternalInconsistencyException
    format: @"Stop capture before changing connections"];
  if (![self canAddOutput: value])
    {
      [NSException raise: NSInvalidArgumentException
                  format: @"Invalid or duplicate capture output"];
    }
  [_outputs addObject: value];
}

- (void) removeOutput: (AVCaptureOutput *)value
{
  if (_captureTimer) [NSException raise: NSInternalInconsistencyException
    format: @"Stop capture before changing connections"];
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
  return _captureTimer != nil;
}

- (GSAVSampleBuffer *) latestVideoFrame
{
  return _latestVideoFrame;
}

- (void) _capture: (NSTimer *)timer
{
  id input = [_inputs firstObject];
  GSAVSampleBuffer *sample;
  if ([input isKindOfClass: [AVCaptureDeviceInput class]])
    {
      sample = [input _copyAudioSample];
      if (!sample) return;
    }
  else
    {
      CMTime time = CMTimeMakeWithSeconds(
        [[NSProcessInfo processInfo] systemUptime] - _captureStart, 10000);
      sample = [input copySampleBufferAtTime: time];
      if (!sample)
        {
          [self stopRunning];
          return;
        }
      ASSIGN(_latestVideoFrame, sample);
    }
  for (id output in [self outputs])
    if ([[output connectionWithMediaType: [sample mediaType]] isActive])
      [output appendSampleBuffer: sample];
  RELEASE(sample);
}

- (void) startRunning
{
  if (_captureTimer) return;
  id input = [_inputs firstObject];
  BOOL audio = [input isKindOfClass: [AVCaptureDeviceInput class]];
  if (_configurationDepth || [_inputs count] != 1
      || (!audio && ![input isKindOfClass: [AVCaptureScreenInput class]]))
    AVRaiseUnsupportedBackend(@"Capture requires one screen or audio input");
  double interval = audio ? 0.02 : CMTimeGetSeconds([input minFrameDuration]);
  if (interval <= 0)
    [NSException raise: NSInvalidArgumentException format: @"Invalid frame interval"];
  if (audio && ![input _startCapture])
    AVRaiseUnsupportedBackend(@"Cannot open audio input");
  DESTROY(_latestVideoFrame);
  NSString *type = audio ? AVMediaTypeAudio : AVMediaTypeVideo;
  for (id output in _outputs)
    if ((!audio && [output isKindOfClass: [AVCaptureVideoDataOutput class]])
        || (audio && [output isKindOfClass: [AVCaptureAudioDataOutput class]])
        || (!audio && [output isKindOfClass: [AVCapturePhotoOutput class]])
        || (audio && [output isKindOfClass: [AVCaptureAudioPreviewOutput class]])
        || ([output isKindOfClass: [AVCaptureFileOutput class]]
          && [[output mediaType] isEqual: type]))
      [output _setCapturePorts: [input ports]];
  _captureStart = [[NSProcessInfo processInfo] systemUptime];
  _captureTimer = RETAIN([GSAVRunLoopTimer schedule: interval
    target: self selector: @selector(_capture:)]);
  [self _capture: _captureTimer];
  if (!_captureTimer) AVRaiseUnsupportedBackend(@"Cannot read X11 screen");
}

- (void) stopRunning
{
  if (!_captureTimer) return;
  [_captureTimer invalidate];
  DESTROY(_captureTimer);
  if ([[_inputs firstObject] isKindOfClass: [AVCaptureDeviceInput class]])
    [[_inputs firstObject] _stopCapture];
  for (AVCaptureOutput *output in [self outputs])
    {
      if (![[output connections] count]) continue;
      if ([output isKindOfClass: [AVCaptureFileOutput class]])
        [(AVCaptureFileOutput *)output stopRecording];
      [output _setCapturePorts: nil];
    }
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
