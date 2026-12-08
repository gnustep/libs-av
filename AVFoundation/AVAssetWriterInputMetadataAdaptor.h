/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVAssetWriterInputMetadataAdaptor_h_GNUSTEP_INCLUDE
#define _AVAssetWriterInputMetadataAdaptor_h_GNUSTEP_INCLUDE

#import <AVFoundation/AVAssetWriterInput.h>
#import <AVFoundation/AVTimedMetadataGroup.h>

@interface AVAssetWriterInputMetadataAdaptor : NSObject
{
  AVAssetWriterInput *_assetWriterInput;
  CMTime _lastTime;
}

/**
 * Returns an autoreleased adaptor for <var>input</var>, or nil unless the
 * input has metadata media type and id3 output settings.
 */
+ (id) assetWriterInputMetadataAdaptorWithAssetWriterInput:
  (AVAssetWriterInput *)input;

/**
 * Initializes an adaptor retaining <var>input</var>. Returns nil unless it
 * is a metadata input configured with GSAVMetadataFormatKey equal to id3.
 */
- (id) initWithAssetWriterInput: (AVAssetWriterInput *)input;

/**
 * Returns the metadata writer input used by this adaptor.
 */
- (AVAssetWriterInput *) assetWriterInput;

/**
 * Encodes supported ID3 items in <var>group</var> and appends a sample.
 * Requires a numeric timestamp, zero duration, and timestamps that do not
 * decrease. Returns YES on success or NO when not ready or on failure;
 * inspect the writer error for details.
 */
- (BOOL) appendTimedMetadataGroup: (AVTimedMetadataGroup *)group;

@end

#endif
