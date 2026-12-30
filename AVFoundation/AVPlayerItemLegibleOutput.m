/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import "AVAssetReader.h"
#import "AVAssetReaderTrackOutput.h"
#import "AVMediaFormat.h"
#import "GSAVMediaBackendPrivate.h"
#import "AVMutableMetadataItem.h"
#import <AVFoundation/AVPlayerItemLegibleOutput.h>
#import <AVFoundation/AVMetadataItem.h>
#import <AVFoundation/AVTimedMetadataGroup.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

/* FFmpeg ASS packets have eight comma-separated fields before the text.
 * Commas after that belong to the dialogue. */
static NSString *
GSAVASSDialogue(NSString *packet)
{
  if (!packet) return nil;
  NSUInteger start = 0;
  for (NSUInteger i = 0; i < 8; i++)
    {
      NSRange comma = [packet rangeOfString: @"," options: 0
        range: NSMakeRange(start, [packet length] - start)];
      if (comma.location == NSNotFound) return nil;
      start = NSMaxRange(comma);
    }
  NSMutableString *text = [NSMutableString string];
  while (start < [packet length])
    {
      NSRange remaining = NSMakeRange(start, [packet length] - start);
      NSRange tag = [packet rangeOfString: @"{" options: 0 range: remaining];
      if (tag.location == NSNotFound) break;
      NSRange end = [packet rangeOfString: @"}" options: 0
        range: NSMakeRange(tag.location, [packet length] - tag.location)];
      if (end.location == NSNotFound) break;
      [text appendString: [packet substringWithRange:
        NSMakeRange(start, tag.location - start)]];
      start = NSMaxRange(end);
    }
  [text appendString: [packet substringFromIndex: start]];
  [text replaceOccurrencesOfString: @"\\N" withString: @"\n"
    options: NSCaseInsensitiveSearch range: NSMakeRange(0, [text length])];
  [text replaceOccurrencesOfString: @"\\h" withString: @" "
    options: 0 range: NSMakeRange(0, [text length])];
  return text;
}

static void
GSAVAddCue(NSMutableArray *groups, NSString *text, CMTimeRange range)
{
  if (![text length] || !AVTimeIsNumeric(range.start)
      || !AVTimeIsNumeric(range.duration) || range.duration.value <= 0)
    return;
  AVMutableMetadataItem *item = AUTORELEASE([AVMutableMetadataItem new]);
  [item setKey: @"text"];
  [item setValue: text];
  AVTimedMetadataGroup *group = AUTORELEASE([[AVTimedMetadataGroup alloc]
    initWithItems: [NSArray arrayWithObject: item] timeRange: range]);
  [groups addObject: group];
}

@implementation AVPlayerItemLegibleOutput
@synthesize cues = _cues;

- (void) setCues: (NSArray *)cues
{
  ASSIGNCOPY(_cues, cues);
  _automaticCues = NO;
}

- (void) _attachToAsset: (AVAsset *)asset
{
  if (!_cues || _automaticCues)
    {
      DESTROY(_cues);
      [self loadCuesFromAsset: asset];
      _automaticCues = YES;
    }
}

- (NSArray *) stringsAtTime: (CMTime)time
{
  NSMutableArray *strings = [NSMutableArray array];
  if (!AVTimeIsNumeric(time))
    return strings;
  for (AVTimedMetadataGroup *cue in _cues)
    {
      CMTimeRange range = [cue timeRange];
      if (!AVTimeIsNumeric(range.start) || !AVTimeIsNumeric(range.duration))
        continue;
      // Subtract in integer ticks before converting to seconds so that
      // an exact end time never rounds back into the cue.
      int64_t elapsed = (int64_t)time.value * range.start.timescale
        - (int64_t)range.start.value * time.timescale;
      int64_t scale = (int64_t)time.timescale * range.start.timescale;
      if (elapsed >= 0 && (double)elapsed / scale < CMTimeGetSeconds(range.duration))
        for (AVMetadataItem *item in [cue items])
          if ([[item value] isKindOfClass: [NSString class]])
            [strings addObject: [item value]];
    }
  return strings;
}

- (BOOL) loadCuesFromAsset: (AVAsset *)asset
{
  for (AVAssetTrack *track in [asset tracksWithMediaType: AVMediaTypeText])
    if ([self loadCuesFromAsset: asset track: track])
      return YES;
  return NO;
}

- (BOOL) loadCuesFromAsset: (AVAsset *)asset track: (AVAssetTrack *)track
{
  if (!asset || !track || [[asset tracksWithMediaType: AVMediaTypeText]
        indexOfObjectIdenticalTo: track] == NSNotFound)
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
#ifdef AVFOUNDATION_HAVE_FFMPEG_MEDIA
  GSAVClosedCaptionDecoder *decoder = nil;
#endif
  GSAVSampleBuffer *sample;
  while ((sample = [output copyNextSampleBuffer]))
    {
      @autoreleasepool
      {
        NSString *format = [sample formatName];
#ifdef AVFOUNDATION_HAVE_FFMPEG_MEDIA
        if (decoder || [format isEqual: @"eia_608"])
          {
            if (!decoder)
              decoder = [[GSAVClosedCaptionDecoder alloc] initWithSample: sample];
            if (!decoder)
              {
                RELEASE(sample);
                [reader cancelReading];
                return NO;
              }
            CMTimeRange range = kCMTimeRangeInvalid;
            for (NSString *event in [decoder decodeSample: sample timeRange: &range])
              GSAVAddCue(groups, GSAVASSDialogue(event), range);
            RELEASE(sample);
            continue;
          }
#endif
        NSData *data = [sample data];
        BOOL ass = [format isEqual: @"ass"] || [format isEqual: @"ssa"];
        if ([format isEqual: @"mov_text"] && [data length] >= 2)
          {
            const unsigned char *bytes = [data bytes];
            NSUInteger count = bytes[0] * 256 + bytes[1];
            data = count <= [data length] - 2
                     ? [data subdataWithRange: NSMakeRange(2, count)]
                     : nil;
          }
        else if (!ass && ![format isEqual: @"subrip"] && ![format isEqual: @"webvtt"]
                 && ![format isEqual: @"text"])
          {
            RELEASE(sample);
            [reader cancelReading];
            return NO;
          }
        NSString *text = data ? AUTORELEASE([[NSString alloc]
                                  initWithData: data
                                      encoding: NSUTF8StringEncoding])
                              : nil;
        if (ass) text = GSAVASSDialogue(text);
        GSAVAddCue(groups, text, CMTimeRangeMake([sample presentationTimeStamp],
          [sample duration]));
        RELEASE(sample);
      }
    }
#ifdef AVFOUNDATION_HAVE_FFMPEG_MEDIA
  RELEASE(decoder);
#endif
  if ([reader status] != AVAssetReaderStatusCompleted || ![groups count])
    return NO;
  [self setCues: groups];
  return YES;
}

- (void) dealloc
{
  RELEASE(_cues);
  DEALLOC
}

@end
#endif
