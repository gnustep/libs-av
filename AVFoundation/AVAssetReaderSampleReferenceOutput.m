/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVAssetReaderSampleReferenceOutput.h>
#import <AVFoundation/AVAssetTrack.h>
#import <AVFoundation/AVURLAsset.h>
#import <AVFoundation/AVAssetReader.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVAssetReaderSampleReferenceOutput

+ (id) assetReaderSampleReferenceOutputWithTrack: (AVAssetTrack *)track
{
  return AUTORELEASE([[self alloc] initWithTrack: track]);
}

- (id) initWithTrack: (AVAssetTrack *)track
{
  return [super initWithTrack: track outputSettings: nil];
}

- (NSURL *) sampleReferenceURL
{
  return [(AVURLAsset *)[_reader asset] URL];
}

@end
#endif
