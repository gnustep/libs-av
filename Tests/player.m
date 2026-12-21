/* SPDX-License-Identifier: LGPL-2.0-or-later */
#import <AVFoundation/AVFoundation.h>
#include <assert.h>

static void
runFor(double seconds)
{
  [[NSRunLoop currentRunLoop] runUntilDate:
    [NSDate dateWithTimeIntervalSinceNow: seconds]];
}

int main(int argc, char **argv)
{
  CREATE_AUTORELEASE_POOL(pool);
  NSURL *url = [NSURL fileURLWithPath: [NSString stringWithUTF8String: argv[1]]];
  AVPlayerItem *first = [AVPlayerItem playerItemWithURL: url];
  AVPlayerItem *second = [AVPlayerItem playerItemWithURL: url];
  AVQueuePlayer *player = [AVQueuePlayer queuePlayerWithItems:
    [NSArray arrayWithObjects: first, second, nil]];
  AVPlayerItemVideoOutput *output = [AVPlayerItemVideoOutput new];
  GSAVSampleBuffer *frame;
  CMTime time;
  [first addOutput: output];
  [player play];
  assert([player hasAudioOutput] == (argc == 4));
  runFor(0.15);
  [player pause];
  time = [player currentTime];
  assert(CMTimeGetSeconds(time) > 0);
  runFor(0.06);
  assert(CMTimeGetSeconds([player currentTime]) == CMTimeGetSeconds(time));
  [player seekToTime: CMTimeMake(55, 100)];
  time = [player currentTime];
  assert([output hasNewPixelBufferForItemTime: time]);
  frame = [output copySampleBufferForItemTime: time itemTimeForDisplay: NULL];
  assert([frame width] == 64 && [frame height] == 48);
  assert(CMTimeGetSeconds([frame presentationTimeStamp]) >= 0.55);
  assert(![output hasNewPixelBufferForItemTime: time]);
  RELEASE(frame);
  [player play];
  for (int i = 0; i < 100 && [player currentItem] == first; i++) runFor(0.02);
  assert([player currentItem] == second && [player rate] == 1);
  assert([player hasAudioOutput] == (argc == 4));
  [player setRate: 2];
  for (int i = 0; i < 100 && [player currentItem]; i++) runFor(0.02);
  assert(![player currentItem] && ![player rate]);
  [player replaceCurrentItemWithPlayerItem: [AVPlayerItem playerItemWithURL:
    [NSURL URLWithString: @"https://example.invalid/unsupported.mp4"]]];
  [player play];
  assert([player status] == AVPlayerStatusFailed && [player error]);
  for (int i = 2; i <= 3; i++)
    {
      NSURL *single = [NSURL fileURLWithPath: [NSString stringWithUTF8String: argv[i]]];
      AVPlayerItem *item = [AVPlayerItem playerItemWithURL: single];
      assert([[[item asset] tracks] count] == 1);
      [player replaceCurrentItemWithPlayerItem: item];
      [player play];
      if (i == 3 && argc > 4)
        assert([player status] == AVPlayerStatusFailed && [player error]);
      else
        {
          runFor(0.1);
          assert([player rate] && CMTimeGetSeconds([player currentTime]) > 0);
          assert([player hasAudioOutput] == (i == 3));
        }
    }
  [player removeAllItems];
  [first removeOutput: output];
  RELEASE(output);
  NSLog(@"PASS: playback, seek, queue advance, end and unsupported URL");
  RELEASE(pool);
  return 0;
}
