/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVPlayerLayer.h>
#import <AVFoundation/AVPlayer.h>
#import <AVFoundation/AVRenderedCaptionImage.h>
#import <AVFoundation/AVPlayerVideoOutput.h>
#import <AVFoundation/GSAVSampleBuffer.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVRenderedCaptionImage (LayerRendering)
- (id) initWithText: (NSString *)text timeRange: (CMTimeRange)range
              width: (int)width fontSize: (int)size;
@end

@implementation AVPlayerLayer

+ (id) playerLayerWithPlayer: (AVPlayer *)player
{
  AVPlayerLayer *layer = AUTORELEASE([self new]);
  [layer setPlayer: player];
  return layer;
}

- (AVPlayer *) player
{
  return [_output player];
}

- (void) setPlayer: (AVPlayer *)player
{
  [_output detach];
  DESTROY(_output);
  if (player)
    _output = [[AVPlayerVideoOutput alloc] initWithPlayer: player];
}

- (GSAVSampleBuffer *) copyCurrentSampleBuffer
{
  GSAVSampleBuffer *sample = [_output copyCurrentSampleBuffer];
#ifdef AVFOUNDATION_HAVE_CAIRO
  AVPlayer *player = [self player];
  if (!sample) return nil;
  NSArray *strings = [[player currentItem] subtitleStringsAtTime: [player currentTime]];
  if ([strings count])
    {
      int width = [sample width], height = [sample height];
      CMTimeRange range = CMTimeRangeMake([sample presentationTimeStamp],
                                         [sample duration]);
      AVRenderedCaptionImage *caption = [[AVRenderedCaptionImage alloc]
        initWithText: [strings componentsJoinedByString: @"\n"]
           timeRange: range width: width fontSize: MAX(8, height / 20)];
      GSAVSampleBuffer *strip = [caption image];
      if (strip)
        {
          int rows = MIN(height, [strip height]);
          int top = MAX(0, height - rows - height / 20);
          NSUInteger stride = (NSUInteger)width * 3;
          NSMutableData *rgb = [[sample data] mutableCopy];
          [rgb replaceBytesInRange: NSMakeRange(top * stride, rows * stride)
                         withBytes: [[strip data] bytes]];
          GSAVSampleBuffer *result = [GSAVSampleBuffer sampleBufferWithRGB24Data: rgb
            width: width height: height presentationTime: range.start
            duration: range.duration];
          RELEASE(rgb);
          if (result)
            {
              RELEASE(sample);
              sample = RETAIN(result);
            }
        }
      RELEASE(caption);
    }
#endif
  return sample;
}

- (BOOL) isReadyForDisplay
{
  GSAVSampleBuffer *sample = [_output copyCurrentSampleBuffer];
  BOOL ready = sample != nil;
  RELEASE(sample);
  return ready;
}

- (void) dealloc
{
  [_output detach];
  RELEASE(_output);
  DEALLOC
}

@end
#endif
