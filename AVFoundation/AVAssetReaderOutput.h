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

/**
 * Returns the media type identifier, such as AVMediaTypeAudio.
 */
- (NSString *) mediaType;

/**
 * Returns the sample copying preference. Returned samples remain valid
 * independently of the reader.
 */
- (BOOL) alwaysCopiesSampleData;

/**
 * Stores <var>copies</var> as the sample copying preference. Samples always
 * retain their underlying storage in this implementation.
 */
- (void) setAlwaysCopiesSampleData: (BOOL)copies;

/**
 * Returns the next retained sample, or nil at end of input or on failure.
 * The caller must release the sample. Inspect the reader's status and error
 * to distinguish completion from failure.
 */
- (GSAVSampleBuffer *) copyNextSampleBuffer;

@end

#endif
