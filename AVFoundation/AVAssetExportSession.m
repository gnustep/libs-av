/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVAssetExportSession.h>
#import <AVFoundation/AVAssetImageGenerator.h>
#import "GSAVAssetIOPrivate.h"

NSString * const AVAssetExportPresetPassthrough = @"AVAssetExportPresetPassthrough";
NSString * const AVAssetExportPresetHighestQuality = @"AVAssetExportPresetHighestQuality";
NSString * const AVAssetExportPresetAppleM4A = @"AVAssetExportPresetAppleM4A";

@implementation AVAssetExportSession

+ (NSArray *) allExportPresets
{
  if (!GSAVMediaBackendAvailable()) return [NSArray array];
  return [NSArray arrayWithObjects: AVAssetExportPresetPassthrough,
    AVAssetExportPresetHighestQuality, AVAssetExportPresetAppleM4A, nil];
}

+ (NSArray *) exportPresetsCompatibleWithAsset: (AVAsset *)asset
{
  if ([[asset tracks] count] == 0) return [NSArray array];
  return [self allExportPresets];
}

- (id) initWithAsset: (AVAsset *)asset presetName: (NSString *)preset
{
  self = [super init];
  if (self != nil)
    {
      if (![[[self class] exportPresetsCompatibleWithAsset: asset]
        containsObject: preset]) { RELEASE(self); return nil; }
      ASSIGN(_asset, asset);
      ASSIGNCOPY(_presetName, preset);
      _timeRange = CMTimeRangeMake(kCMTimeZero, kCMTimeIndefinite);
    }
  return self;
}

- (void) dealloc
{
  RELEASE(_asset);
  RELEASE(_presetName);
  RELEASE(_outputURL);
  RELEASE(_outputFileType);
  RELEASE(_error);
  RELEASE(_reader);
  RELEASE(_writer);
  DEALLOC
}

- (AVAsset *) asset
{
  return _asset;
}

- (NSString *) presetName
{
  return _presetName;
}

- (NSURL *) outputURL
{
  return _outputURL;
}

- (void) setOutputURL: (NSURL *)URL
{
  @synchronized (self)
    {
      if (_status != AVAssetExportSessionStatusUnknown)
        [NSException raise: NSInternalInconsistencyException
          format: @"Cannot change an active export"];
      ASSIGNCOPY(_outputURL, URL);
    }
}

- (NSString *) outputFileType
{
  return _outputFileType;
}

- (void) setOutputFileType: (NSString *)fileType
{
  @synchronized (self)
    {
      if (_status != AVAssetExportSessionStatusUnknown)
        [NSException raise: NSInternalInconsistencyException
          format: @"Cannot change an active export"];
      ASSIGNCOPY(_outputFileType, fileType);
    }
}

- (NSArray *) supportedFileTypes
{
  if ([_presetName isEqual: AVAssetExportPresetAppleM4A])
    return [NSArray arrayWithObject: AVFileTypeAppleM4A];
  return [NSArray arrayWithObjects: AVFileTypeMPEG4, AVFileTypeQuickTimeMovie,
    GSAVFileTypeMatroska, GSAVFileTypeMPEGTS, nil];
}

- (CMTimeRange) timeRange
{
  return _timeRange;
}

- (void) setTimeRange: (CMTimeRange)range
{
  @synchronized (self)
    {
      if (_status != AVAssetExportSessionStatusUnknown
        || !GSAVValidateTimeRange(range))
        [NSException raise: NSInvalidArgumentException format: @"Invalid range"];
      _timeRange = range;
    }
}

- (AVAssetExportSessionStatus) status
{
  @synchronized (self) { return _status; }
}

- (NSError *) error
{
  @synchronized (self) { return AUTORELEASE(RETAIN(_error)); }
}

- (float) progress
{
  @synchronized (self) { return _progress; }
}

- (BOOL) exportAndReturnError: (NSError **)outError
{
  NSError *failure = nil;
  NSMutableArray *outputs = [NSMutableArray array];
  NSMutableArray *inputs = [NSMutableArray array];
  NSMutableIndexSet *finished = [NSMutableIndexSet indexSet];
  NSEnumerator *enumerator;
  AVAssetTrack *track;
  BOOL passthrough = [_presetName isEqual: AVAssetExportPresetPassthrough];
  BOOL audioOnly = [_presetName isEqual: AVAssetExportPresetAppleM4A];
  NSUInteger i;
  double duration;

  if (outError != NULL) *outError = nil;
  @synchronized (self)
    {
      if (_status != AVAssetExportSessionStatusUnknown) return NO;
      _status = AVAssetExportSessionStatusExporting;
    }
  _reader = [[AVAssetReader alloc] initWithAsset: _asset error: &failure];
  if (_reader == nil) goto done;
  [_reader setTimeRange: _timeRange];
  if (![[self supportedFileTypes] containsObject: _outputFileType])
    { failure = GSAVMediaError(@"Unsupported export file type", 0); goto done; }
  _writer = [[AVAssetWriter alloc] initWithURL: _outputURL
    fileType: _outputFileType error: &failure];
  if (_writer == nil) goto done;
  enumerator = [[_asset tracks] objectEnumerator];
  while ((track = [enumerator nextObject]) != nil)
    {
      NSString *type = [track mediaType];
      NSDictionary *settings = nil;
      AVAssetReaderTrackOutput *output;
      AVAssetWriterInput *input;
      BOOL video = [type isEqual: AVMediaTypeVideo];
      BOOL audio = [type isEqual: AVMediaTypeAudio];

      if (audioOnly && !audio) continue;
      if (!video && !audio && ![type isEqual: AVMediaTypeMetadata])
        { failure = GSAVMediaError(@"Unsupported export track type", 0); goto done; }
      if (!passthrough && video)
        {
          AVAssetImageGenerator *generator =
            [AVAssetImageGenerator assetImageGeneratorWithAsset: _asset];
          GSAVSampleBuffer *sample = [generator copyImageAtTime: _timeRange.start
            actualTime: NULL error: &failure];
          if (sample == nil) goto done;
          settings = [NSDictionary dictionaryWithObjectsAndKeys:
            GSAVVideoCodecMPEG4, AVVideoCodecKey,
            [NSNumber numberWithInt: [sample width]], AVVideoWidthKey,
            [NSNumber numberWithInt: [sample height]], AVVideoHeightKey, nil];
          RELEASE(sample);
        }
      else if (!passthrough && audio)
        settings = [NSDictionary dictionaryWithObjectsAndKeys:
          @"aac", GSAVAudioCodecKey,
          [NSNumber numberWithInt: 48000], AVSampleRateKey,
          [NSNumber numberWithInt: 2], AVNumberOfChannelsKey, nil];
      else if ([type isEqual: AVMediaTypeMetadata])
        settings = [NSDictionary dictionaryWithObject: @"id3"
          forKey: GSAVMetadataFormatKey];
      output = [AVAssetReaderTrackOutput assetReaderTrackOutputWithTrack: track
        outputSettings: passthrough || [type isEqual: AVMediaTypeMetadata]
          ? nil : [NSDictionary dictionary]];
      input = [AVAssetWriterInput assetWriterInputWithMediaType: type
        outputSettings: settings];
      [_reader addOutput: output];
      [_writer addInput: input];
      [outputs addObject: output];
      [inputs addObject: input];
    }
  if (![_reader startReading]) { failure = [_reader error]; goto done; }
  if (![_writer startWriting]) { failure = [_writer error]; goto done; }
  [_writer startSessionAtSourceTime: _timeRange.start];
  duration = AVTimeIsNumeric(_timeRange.duration)
    ? CMTimeGetSeconds(_timeRange.duration) : CMTimeGetSeconds([_asset duration]);
  while ([finished count] < [outputs count])
    {
      if ([self status] == AVAssetExportSessionStatusCancelled) goto done;
      for (i = 0; i < [outputs count]; i++)
        {
          GSAVSampleBuffer *sample;
          AVAssetWriterInput *input = [inputs objectAtIndex: i];
          if ([finished containsIndex: i]) continue;
          sample = [[outputs objectAtIndex: i] copyNextSampleBuffer];
          if (sample == nil)
            {
              if ([_reader error] != nil) { failure = [_reader error]; goto done; }
              [finished addIndex: i];
              [input markAsFinished];
              continue;
            }
          if (![input appendSampleBuffer: sample])
            {
              failure = [_writer error];
              if (failure == nil) failure = GSAVMediaError(@"Export interrupted", 0);
              RELEASE(sample);
              goto done;
            }
          @synchronized (self)
            {
              if (duration > 0) _progress = MIN(0.99, MAX(_progress,
                (CMTimeGetSeconds([sample presentationTimeStamp])
                  - CMTimeGetSeconds(_timeRange.start)) / duration));
            }
          RELEASE(sample);
        }
    }
  @synchronized (self)
    {
      if (_status != AVAssetExportSessionStatusCancelled)
        {
          if (![_writer finishWriting]) failure = [_writer error];
          else { _status = AVAssetExportSessionStatusCompleted; _progress = 1; }
        }
    }
done:
  @synchronized (self)
    {
      if (_status != AVAssetExportSessionStatusCompleted)
        {
          [_reader cancelReading];
          [_writer cancelWriting];
          if (_status != AVAssetExportSessionStatusCancelled)
            {
              ASSIGN(_error, failure);
              _status = AVAssetExportSessionStatusFailed;
            }
        }
      if (outError != NULL) *outError = AUTORELEASE(RETAIN(_error));
      return _status == AVAssetExportSessionStatusCompleted;
    }
}

- (void) cancelExport
{
  @synchronized (self)
    {
      if (_status == AVAssetExportSessionStatusCompleted
        || _status == AVAssetExportSessionStatusFailed) return;
      _status = AVAssetExportSessionStatusCancelled;
      [_reader cancelReading];
      [_writer cancelWriting];
    }
}

@end
