/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVAssetReaderOutput_h_GNUSTEP_INCLUDE
#define _AVAssetReaderOutput_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>
#import <AVFoundation/GSAVSampleBuffer.h>

@class AVAssetReader;

@interface AVAssetReaderOutput : NSObject
{
  AVAssetReader *_reader;
  id _decoder;
  BOOL _alwaysCopiesSampleData;
}

- (NSString *) mediaType;
- (BOOL) alwaysCopiesSampleData;
- (void) setAlwaysCopiesSampleData: (BOOL)copies;
- (GSAVSampleBuffer *) copyNextSampleBuffer;

@end

#endif
