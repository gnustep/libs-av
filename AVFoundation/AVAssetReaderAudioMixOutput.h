/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVAssetReaderAudioMixOutput_h_GNUSTEP_INCLUDE
#define _AVAssetReaderAudioMixOutput_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>
#import <AVFoundation/AVAssetReaderTrackOutput.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)
@class AVAudioMix;

@interface AVAssetReaderAudioMixOutput : AVAssetReaderTrackOutput
{
  NSArray *_audioTracks;
  AVAudioMix *_audioMix;
}
@property (nonatomic, readonly) NSArray *audioTracks;
@property (nonatomic, retain) AVAudioMix *audioMix;

+ (id) assetReaderAudioMixOutputWithAudioTracks: (NSArray *)tracks
                                 audioSettings: (NSDictionary *)settings;

- (id) initWithAudioTracks: (NSArray *)tracks
            audioSettings: (NSDictionary *)settings;

- (NSDictionary *) audioSettings;
@end
#endif
#endif
