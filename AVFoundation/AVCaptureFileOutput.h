/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVCaptureFileOutput_h_GNUSTEP_INCLUDE
#define _AVCaptureFileOutput_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>
#import <AVFoundation/AVCaptureOutput.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)
@class AVAssetWriter;
@class AVAssetWriterInput;
@class GSAVSampleBuffer;
@class AVCaptureFileOutput;
@protocol AVCaptureFileOutputRecordingDelegate

- (void) captureOutput: (AVCaptureFileOutput *)output
  didFinishRecordingToOutputFileAtURL: (NSURL *)url
                      fromConnections: (NSArray *)connections
                                error: (NSError *)error;
@end

@interface AVCaptureFileOutput : AVCaptureOutput
{
  BOOL _recording;
  AVAssetWriter *_writer;
  AVAssetWriterInput *_input;
  id _delegate;
  NSURL *_outputFileURL;
  NSError *_error;
  NSInteger _recordedFrameCount;
}
@property (nonatomic, readonly) NSURL *outputFileURL;
@property (nonatomic, readonly) NSError *error;
@property (nonatomic, readonly) NSInteger recordedFrameCount;

- (BOOL) isRecording;

- (NSString *) mediaType;

- (NSString *) fileType;

- (NSDictionary *) settingsForSample: (GSAVSampleBuffer *)sample;

- (void) startRecordingToOutputFileURL: (NSURL *)url recordingDelegate: (id)delegate;

- (BOOL) appendSampleBuffer: (GSAVSampleBuffer *)sample;

- (void) stopRecording;
@end
#endif
#endif
