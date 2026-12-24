/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import "GSAVAssetIOPrivate.h"
#import <AVFoundation/AVURLAsset.h>

#import "GSAVTrackMixer.h"
#import "AVAssetReaderAudioMixOutput.h"
#import "AVAssetReaderVideoCompositionOutput.h"

static NSArray *GSAVTracksForOutput(AVAssetReaderTrackOutput *output)
{
  if ([output isKindOfClass: [AVAssetReaderAudioMixOutput class]])
    return [(AVAssetReaderAudioMixOutput *)output audioTracks];
  if ([output isKindOfClass: [AVAssetReaderVideoCompositionOutput class]])
    return [(AVAssetReaderVideoCompositionOutput *)output videoTracks];
  return nil;
}

@implementation AVAssetReader

+ (id) assetReaderWithAsset: (AVAsset *)asset error: (NSError **)error
{
  return AUTORELEASE([[self alloc] initWithAsset: asset error: error]);
}

- (id) initWithAsset: (AVAsset *)asset error: (NSError **)error
{
  self = [super init];
  if (error != NULL) *error = nil;
  if (self != nil)
    {
      if (!GSAVMediaBackendAvailable() || ![asset respondsToSelector:
        @selector(URL)] || ![[(AVURLAsset *)asset URL] isFileURL]
        || [[asset tracks] count] == 0)
        {
          if (error != NULL) *error = GSAVMediaError(
            @"A readable local media asset and FFmpeg backend are required", 0);
          RELEASE(self);
          return nil;
        }
      ASSIGN(_asset, asset);
      _outputs = [[NSMutableArray alloc] init];
      _timeRange = CMTimeRangeMake(kCMTimeZero, kCMTimeIndefinite);
    }
  return self;
}

- (void) dealloc
{
  NSEnumerator *enumerator = [_outputs objectEnumerator];
  AVAssetReaderOutput *output;

  while ((output = [enumerator nextObject]) != nil)
    { [output _setReader: nil]; [output _setDecoder: nil]; }
  RELEASE(_asset);
  RELEASE(_outputs);
  RELEASE(_error);
  DEALLOC
}

- (AVAsset *) asset
{
  return _asset;
}

- (NSArray *) outputs
{
  return AUTORELEASE([_outputs copy]);
}

- (AVAssetReaderStatus) status
{
  @synchronized (self) { return _status; }
}

- (NSError *) error
{
  @synchronized (self) { return AUTORELEASE(RETAIN(_error)); }
}

- (CMTimeRange) timeRange
{
  return _timeRange;
}

- (void) setTimeRange: (CMTimeRange)range
{
  @synchronized (self)
    {
      if (_status != AVAssetReaderStatusUnknown || !GSAVValidateTimeRange(range))
        [NSException raise: NSInvalidArgumentException
          format: @"Set a valid time range before starting the reader"];
      _timeRange = range;
    }
}

- (BOOL) canAddOutput: (AVAssetReaderOutput *)output
{
  for (AVAssetTrack *track in GSAVTracksForOutput((AVAssetReaderTrackOutput *)output))
    if ([[_asset tracks] indexOfObjectIdenticalTo: track] == NSNotFound)
      return NO;
  return _status == AVAssetReaderStatusUnknown
    && [output isKindOfClass: [AVAssetReaderTrackOutput class]]
    && [output _reader] == nil
    && [[_asset tracks] indexOfObjectIdenticalTo:
      [(AVAssetReaderTrackOutput *)output track]] != NSNotFound;
}

- (void) addOutput: (AVAssetReaderOutput *)output
{
  @synchronized (self)
    {
      if (![self canAddOutput: output])
        [NSException raise: NSInvalidArgumentException
          format: @"Reader output must belong to this asset and be unattached"];
      [_outputs addObject: output];
      [output _setReader: self];
    }
}

- (BOOL) startReading
{
  @synchronized (self)
    {
      NSEnumerator *enumerator;
      AVAssetReaderTrackOutput *output;
      NSError *error = nil;

      if (_status != AVAssetReaderStatusUnknown) return NO;
      if ([_outputs count] == 0)
        error = GSAVMediaError(@"Add at least one reader output", 0);
      enumerator = [_outputs objectEnumerator];
      while (error == nil && (output = [enumerator nextObject]) != nil)
        {
          NSArray *tracks = GSAVTracksForOutput(output);
          GSAVDecoder *decoder = tracks
            ? [[GSAVTrackMixer alloc] initWithOutput: output tracks: tracks
                URL: [(AVURLAsset *)_asset URL] range: _timeRange error: &error]
            : [[GSAVDecoder alloc] initWithURL:
            [(AVURLAsset *)_asset URL] streamIndex: [[output track] trackID] - 1
            settings: [output outputSettings] timeRange: _timeRange error: &error];
          [output _setDecoder: decoder];
          RELEASE(decoder);
        }
      if (error != nil)
        {
          ASSIGN(_error, error);
          _status = AVAssetReaderStatusFailed;
          enumerator = [_outputs objectEnumerator];
          while ((output = [enumerator nextObject]) != nil)
            [output _setDecoder: nil];
          return NO;
        }
      _status = AVAssetReaderStatusReading;
      return YES;
    }
}

- (GSAVSampleBuffer *) _copySampleForOutput: (AVAssetReaderOutput *)output
{
  @synchronized (self)
    {
      GSAVSampleBuffer *sample;
      NSError *error = nil;
      NSEnumerator *enumerator;
      AVAssetReaderOutput *candidate;
      BOOL finished = YES;

      if (_status != AVAssetReaderStatusReading) return nil;
      sample = [[output _decoder] copyNextSampleWithError: &error];
      if (error != nil)
        {
          ASSIGN(_error, error);
          _status = AVAssetReaderStatusFailed;
          return nil;
        }
      if (sample == nil)
        {
          enumerator = [_outputs objectEnumerator];
          while ((candidate = [enumerator nextObject]) != nil)
            finished = finished && [[candidate _decoder] atEnd];
          if (finished) _status = AVAssetReaderStatusCompleted;
        }
      return sample;
    }
}

- (void) cancelReading
{
  @synchronized (self)
    {
      NSEnumerator *enumerator;
      AVAssetReaderOutput *output;

      if (_status == AVAssetReaderStatusCompleted
        || _status == AVAssetReaderStatusFailed) return;
      _status = AVAssetReaderStatusCancelled;
      enumerator = [_outputs objectEnumerator];
      while ((output = [enumerator nextObject]) != nil) [output _setDecoder: nil];
    }
}

@end
