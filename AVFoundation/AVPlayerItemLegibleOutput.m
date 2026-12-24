/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import "AVAssetReader.h"
#import "AVAssetReaderTrackOutput.h"
#import "AVMediaFormat.h"
#import "AVMutableMetadataItem.h"
#import "AVAssetReaderOutputMetadataAdaptor.h"
#import <AVFoundation/AVPlayerItemLegibleOutput.h>
#import <AVFoundation/AVMetadataItem.h>
#import <AVFoundation/AVTimedMetadataGroup.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVPlayerItemLegibleOutput
@synthesize cues = _cues;

- (NSArray *) stringsAtTime: (CMTime)time
{
  NSMutableArray *strings = [NSMutableArray array];
  for (AVTimedMetadataGroup *cue in _cues)
    {
      CMTimeRange range = [cue timeRange];
      double t = CMTimeGetSeconds(time) - CMTimeGetSeconds(range.start);
      if (t >= 0 && t < CMTimeGetSeconds(range.duration))
        for (AVMetadataItem *item in [cue items])
          if ([[item value] isKindOfClass: [NSString class]])
            [strings addObject: [item value]];
    }
  return strings;
}

- (BOOL) loadCuesFromAsset: (AVAsset *)asset
{
  AVAssetTrack *track = [[asset tracksWithMediaType: AVMediaTypeText] firstObject];
  if (!track)
    return NO;
  AVAssetReader *reader = [AVAssetReader assetReaderWithAsset: asset error: NULL];
  if (!reader)
    return NO;
  AVAssetReaderTrackOutput *output =
    [AVAssetReaderTrackOutput assetReaderTrackOutputWithTrack: track
                                               outputSettings: nil];
  [reader addOutput: output];
  if (![reader startReading])
    return NO;
  NSMutableArray *groups = [NSMutableArray array];
  GSAVSampleBuffer *sample;
  while ((sample = [output copyNextSampleBuffer]))
    {
      @autoreleasepool
      {
        NSString *format = [sample formatName];
        NSData *data = [sample data];
        if ([format isEqual: @"mov_text"] && [data length] >= 2)
          {
            const unsigned char *bytes = [data bytes];
            NSUInteger count = bytes[0] * 256 + bytes[1];
            data = count <= [data length] - 2
                     ? [data subdataWithRange: NSMakeRange(2, count)]
                     : nil;
          }
        else if (![format isEqual: @"subrip"] && ![format isEqual: @"webvtt"]
                 && ![format isEqual: @"text"])
          data = nil;
        NSString *text = data ? AUTORELEASE([[NSString alloc]
                                  initWithData: data
                                      encoding: NSUTF8StringEncoding])
                              : nil;
        if ([text length])
          {
            AVMutableMetadataItem *item
              = AUTORELEASE([AVMutableMetadataItem new]);
            [item setKey: @"text"];
            [item setValue: text];
            AVTimedMetadataGroup *group
              = AUTORELEASE([[AVTimedMetadataGroup alloc]
                initWithItems: [NSArray arrayWithObject: item]
                    timeRange: CMTimeRangeMake([sample presentationTimeStamp],
                                              [sample duration])]);
            [groups addObject: group];
          }
        RELEASE(sample);
      }
    }
  if ([reader status] != AVAssetReaderStatusCompleted)
    return NO;
  ASSIGNCOPY(_cues, groups);
  return YES;
}

- (void) dealloc
{
  RELEASE(_cues);
  DEALLOC
}

@end
#endif
