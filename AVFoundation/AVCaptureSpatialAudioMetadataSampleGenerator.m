/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVCaptureSpatialAudioMetadataSampleGenerator.h>
#import <AVFoundation/AVMutableMetadataItem.h>
#import <AVFoundation/AVTimedMetadataGroup.h>
#import <AVFoundation/GSAVSampleBuffer.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVCaptureSpatialAudioMetadataSampleGenerator

- (AVTimedMetadataGroup *) metadataForSampleBuffer: (GSAVSampleBuffer *)sample
                                 channelPositions: (NSArray *)positions
{
  if (![sample sampleRate] || [positions count] != [sample channelCount])
    return nil;
  AVMutableMetadataItem *entry = AUTORELEASE([AVMutableMetadataItem new]);
  [entry setKey: @"GSAVChannelPositions"];
  [entry setValue: AUTORELEASE([positions copy])];
  return AUTORELEASE([[AVTimedMetadataGroup alloc]
    initWithItems: [NSArray arrayWithObject: entry]
        timeRange: CMTimeRangeMake([sample presentationTimeStamp],
                                  [sample duration])]);
}

@end
#endif
