/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import "GSAVAssetIOPrivate.h"

@implementation AVAssetReaderOutput

- (id) init
{
  self = [super init];
  if (self != nil) _alwaysCopiesSampleData = YES;
  return self;
}

- (void) dealloc
{
  RELEASE(_decoder);
  DEALLOC
}

- (NSString *) mediaType
{
  return nil;
}

- (BOOL) alwaysCopiesSampleData
{
  return _alwaysCopiesSampleData;
}

- (void) setAlwaysCopiesSampleData: (BOOL)copies
{
  _alwaysCopiesSampleData = copies;
}

- (AVAssetReader *) _reader
{
  return _reader;
}

- (void) _setReader: (AVAssetReader *)reader
{
  _reader = reader;
}

- (GSAVDecoder *) _decoder
{
  return _decoder;
}

- (void) _setDecoder: (GSAVDecoder *)decoder
{
  ASSIGN(_decoder, decoder);
}

- (GSAVSampleBuffer *) copyNextSampleBuffer
{
  return [_reader _copySampleForOutput: self];
}

@end
