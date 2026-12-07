/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import "GSAVAssetIOPrivate.h"

@implementation AVAssetWriterInput

+ (id) assetWriterInputWithMediaType: (NSString *)type
                    outputSettings: (NSDictionary *)settings
{
  return AUTORELEASE([[self alloc] initWithMediaType: type
    outputSettings: settings]);
}

- (id) initWithMediaType: (NSString *)type
         outputSettings: (NSDictionary *)settings
{
  self = [super init];
  if (self != nil)
    {
      if (![type isEqual: AVMediaTypeAudio] && ![type isEqual: AVMediaTypeVideo]
        && ![type isEqual: AVMediaTypeMetadata]) { RELEASE(self); return nil; }
      ASSIGNCOPY(_mediaType, type);
      ASSIGNCOPY(_outputSettings, settings);
    }
  return self;
}

- (void) dealloc
{
  RELEASE(_mediaType);
  RELEASE(_outputSettings);
  DEALLOC
}

- (NSString *) mediaType
{
  return _mediaType;
}

- (NSDictionary *) outputSettings
{
  return _outputSettings;
}

- (BOOL) isReadyForMoreMediaData
{
  return !_finished && [_writer _isReadyForInput: self];
}

- (BOOL) appendSampleBuffer: (GSAVSampleBuffer *)sample
{
  return [_writer _appendSample: sample input: self];
}

- (void) markAsFinished
{
  _finished = YES;
}

- (BOOL) _finished
{
  return _finished;
}

- (AVAssetWriter *) _writer
{
  return _writer;
}

- (void) _setWriter: (AVAssetWriter *)writer
{
  _writer = writer;
}

- (BOOL) _failWithError: (NSError *)error
{
  return [_writer _failWithError: error];
}

- (BOOL) expectsMediaDataInRealTime
{
  return _expectsMediaDataInRealTime;
}

- (void) setExpectsMediaDataInRealTime: (BOOL)expects
{
  _expectsMediaDataInRealTime = expects;
}

@end
