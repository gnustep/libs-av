/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import "GSAVAssetIOPrivate.h"

@implementation AVAssetWriter

+ (id) assetWriterWithURL: (NSURL *)URL fileType: (NSString *)fileType
                   error: (NSError **)error
{
  return AUTORELEASE([[self alloc] initWithURL: URL fileType: fileType error: error]);
}

- (id) initWithURL: (NSURL *)URL fileType: (NSString *)fileType
             error: (NSError **)error
{
  self = [super init];
  if (error != NULL) *error = nil;
  if (self != nil)
    {
      NSArray *types = [NSArray arrayWithObjects: AVFileTypeMPEG4,
        AVFileTypeQuickTimeMovie, AVFileTypeAppleM4A, AVFileTypeWAVE,
        GSAVFileTypeMatroska, GSAVFileTypeMPEGTS, nil];
      if (!GSAVMediaBackendAvailable() || ![URL isFileURL]
        || ![types containsObject: fileType])
        {
          if (error != NULL) *error = GSAVMediaError(
            @"Unsupported writer destination, file type, or missing FFmpeg", 0);
          RELEASE(self);
          return nil;
        }
      ASSIGNCOPY(_outputURL, URL);
      ASSIGNCOPY(_outputFileType, fileType);
      _inputs = [[NSMutableArray alloc] init];
    }
  return self;
}

- (void) dealloc
{
  NSEnumerator *enumerator = [_inputs objectEnumerator];
  AVAssetWriterInput *input;

  while ((input = [enumerator nextObject]) != nil) [input _setWriter: nil];
  RELEASE(_muxer);
  RELEASE(_inputs);
  RELEASE(_outputURL);
  RELEASE(_outputFileType);
  RELEASE(_error);
  DEALLOC
}

- (NSURL *) outputURL
{
  return _outputURL;
}

- (NSString *) outputFileType
{
  return _outputFileType;
}

- (NSArray *) inputs
{
  return AUTORELEASE([_inputs copy]);
}

- (AVAssetWriterStatus) status
{
  @synchronized (self) { return _status; }
}

- (NSError *) error
{
  @synchronized (self) { return AUTORELEASE(RETAIN(_error)); }
}

- (BOOL) canAddInput: (AVAssetWriterInput *)input
{
  return _status == AVAssetWriterStatusUnknown
    && [input isKindOfClass: [AVAssetWriterInput class]]
    && [input _writer] == nil && ![input _finished];
}

- (void) addInput: (AVAssetWriterInput *)input
{
  @synchronized (self)
    {
      if (![self canAddInput: input])
        [NSException raise: NSInvalidArgumentException
          format: @"Add an unattached input before starting the writer"];
      [_inputs addObject: input];
      [input _setWriter: self];
    }
}

- (BOOL) _failWithError: (NSError *)error
{
  @synchronized (self)
    {
      if (_status == AVAssetWriterStatusUnknown
        || _status == AVAssetWriterStatusWriting)
        {
          ASSIGN(_error, error);
          _status = AVAssetWriterStatusFailed;
          DESTROY(_muxer);
        }
      return NO;
    }
}

- (BOOL) startWriting
{
  @synchronized (self)
    {
      NSMutableArray *types = [NSMutableArray array];
      NSMutableArray *settings = [NSMutableArray array];
      NSEnumerator *enumerator = [_inputs objectEnumerator];
      AVAssetWriterInput *input;
      NSError *error = nil;

      if (_status != AVAssetWriterStatusUnknown) return NO;
      while ((input = [enumerator nextObject]) != nil)
        {
          [types addObject: [input mediaType]];
          [settings addObject: [input outputSettings] == nil
            ? (id)[NSNull null] : (id)[input outputSettings]];
        }
      _muxer = [[GSAVMuxer alloc] initWithURL: _outputURL fileType: _outputFileType
        mediaTypes: types settings: settings error: &error];
      if (_muxer == nil) return [self _failWithError: error];
      _status = AVAssetWriterStatusWriting;
      return YES;
    }
}

- (void) startSessionAtSourceTime: (CMTime)time
{
  @synchronized (self)
    {
      if (_status != AVAssetWriterStatusWriting || _sessionStarted
        || !AVTimeIsNumeric(time) || time.epoch != 0)
        {
          [self _failWithError: GSAVMediaError(@"Invalid writer session start", 0)];
          return;
        }
      [_muxer setSessionStart: time];
      _sessionStarted = YES;
    }
}

- (BOOL) _appendSample: (GSAVSampleBuffer *)sample
                input: (AVAssetWriterInput *)input
{
  @synchronized (self)
    {
      NSError *error = nil;
      NSUInteger index;

      if (_status != AVAssetWriterStatusWriting || [input _finished]) return NO;
      index = [_inputs indexOfObjectIdenticalTo: input];
      if (!_sessionStarted || index == NSNotFound
        || ![sample isKindOfClass: [GSAVSampleBuffer class]]
        || ![[sample mediaType] isEqual: [input mediaType]])
        return [self _failWithError: GSAVMediaError(@"Invalid writer sample", 0)];
      if (![_muxer appendSample: sample input: index error: &error])
        return error == nil ? NO : [self _failWithError: error];
      return YES;
    }
}

- (BOOL) _isReadyForInput: (AVAssetWriterInput *)input
{
  @synchronized (self)
    {
      return _status == AVAssetWriterStatusWriting && _sessionStarted
        && [_muxer canAcceptInput: [_inputs indexOfObjectIdenticalTo: input]];
    }
}

- (BOOL) finishWriting
{
  @synchronized (self)
    {
      NSError *error = nil;

      if (_status != AVAssetWriterStatusWriting) return NO;
      if (!_sessionStarted)
        return [self _failWithError: GSAVMediaError(@"No writer session", 0)];
      if (![_muxer finishWithError: &error]) return [self _failWithError: error];
      DESTROY(_muxer);
      _status = AVAssetWriterStatusCompleted;
      return YES;
    }
}

- (void) cancelWriting
{
  @synchronized (self)
    {
      if (_status != AVAssetWriterStatusUnknown
        && _status != AVAssetWriterStatusWriting) return;
      DESTROY(_muxer);
      _status = AVAssetWriterStatusCancelled;
    }
}

@end
