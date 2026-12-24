/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVCaptureFileOutput.h>
#import <AVFoundation/AVAssetWriter.h>
#import <AVFoundation/AVAssetWriterInput.h>
#import <AVFoundation/GSAVSampleBuffer.h>
#import "GSAVMediaBackendPrivate.h"

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVCaptureFileOutput
@synthesize outputFileURL = _outputFileURL;
@synthesize error = _error;
@synthesize recordedFrameCount = _recordedFrameCount;

- (BOOL) isRecording
{
  return _recording;
}

- (NSString *) mediaType
{
  return AVMediaTypeVideo;
}

- (NSString *) fileType
{
  return AVFileTypeMPEG4;
}

- (NSDictionary *) settingsForSample: (GSAVSampleBuffer *)sample
{
  return [NSDictionary
    dictionaryWithObjectsAndKeys: GSAVVideoCodecMPEG4, AVVideoCodecKey,
                                 [NSNumber numberWithInt: [sample width]],
                                 AVVideoWidthKey,
                                 [NSNumber numberWithInt: [sample height]],
                                 AVVideoHeightKey, nil];
}

- (void) startRecordingToOutputFileURL: (NSURL *)url recordingDelegate: (id)delegate
{
  if (_recording)
    return;
  NSError *error = nil;
  ASSIGNCOPY(_outputFileURL, url);
  _recordedFrameCount = 0;
  _writer = [[AVAssetWriter alloc] initWithURL: url
                                      fileType: [self fileType]
                                         error:&error];
  ASSIGN(_error, error);
  ASSIGN(_delegate, delegate);
  _recording = YES;
  if (!_writer)
    [self stopRecording];
}

- (BOOL) appendSampleBuffer: (GSAVSampleBuffer *)sample
{
  if (!_recording || ![[sample mediaType] isEqual: [self mediaType]] ||
      [sample isCompressed])
    return NO;
  if (!_input)
    {
      _input = [[AVAssetWriterInput alloc]
        initWithMediaType: [self mediaType]
           outputSettings: [self settingsForSample: sample]];
      [_writer addInput: _input];
      if (![_writer startWriting])
        {
          [self stopRecording];
          return NO;
        }
      [_writer startSessionAtSourceTime: [sample presentationTimeStamp]];
    }
  if (![_input appendSampleBuffer: sample])
    {
      if ([_writer error])
        [self stopRecording];
      return NO;
    }
  _recordedFrameCount++;
  return YES;
}

- (void) stopRecording
{
  if (!_recording)
    return;
  _recording = NO;
  if (_input && [_writer status] == AVAssetWriterStatusWriting)
    {
      [_input markAsFinished];
      [_writer finishWriting];
    }
  if ([_writer error])
    ASSIGN(_error, [_writer error]);
  else if (!_recordedFrameCount && !_error)
    ASSIGN(_error, GSAVMediaError(@"No samples recorded", 0));
  DESTROY(_input);
  DESTROY(_writer);
  id delegate = AUTORELEASE(_delegate);
  _delegate = nil;
  if ([delegate respondsToSelector:
      @selector(captureOutput:didFinishRecordingToOutputFileAtURL:fromConnections:error:)])
    [delegate captureOutput: self
      didFinishRecordingToOutputFileAtURL: _outputFileURL
                          fromConnections: [self connections]
                                    error: _error];
}

- (void) dealloc
{
  DESTROY(_delegate);
  [self stopRecording];
  RELEASE(_outputFileURL);
  RELEASE(_error);
  DEALLOC
}

@end
#endif
