/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVCaptureAudioFileOutput.h>
#import <AVFoundation/GSAVSampleBuffer.h>
#import <AVFoundation/AVMediaFormat.h>
#import <AVFoundation/GSAVMediaSettings.h>
#import <AVFoundation/AVAudioTypes.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVCaptureAudioFileOutput

- (NSString *) mediaType
{
  return AVMediaTypeAudio;
}

- (NSString *) fileType
{
  return AVFileTypeWAVE;
}

- (NSDictionary *) settingsForSample: (GSAVSampleBuffer *)sample
{
  return [NSDictionary
    dictionaryWithObjectsAndKeys: @"pcm_f32le", GSAVAudioCodecKey,
                                 [NSNumber numberWithInt: [sample sampleRate]],
                                 AVSampleRateKey,
                                 [NSNumber numberWithInt: [sample channelCount]],
                                 AVNumberOfChannelsKey, nil];
}

@end
#endif
