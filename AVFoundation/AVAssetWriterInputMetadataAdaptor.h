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

+ (id) assetWriterInputMetadataAdaptorWithAssetWriterInput:
  (AVAssetWriterInput *)input;
- (id) initWithAssetWriterInput: (AVAssetWriterInput *)input;
- (AVAssetWriterInput *) assetWriterInput;
- (BOOL) appendTimedMetadataGroup: (AVTimedMetadataGroup *)group;

@end

#endif
