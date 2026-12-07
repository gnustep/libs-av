/* Copyright (C) 2026 Free Software Foundation, Inc.
   This file is part of GNUstep. */
#import <Foundation/Foundation.h>
#import <AVFoundation/AVFoundation.h>
#include <math.h>
#define CHECK(test) do { if (!(test)) { NSLog(@"FAIL line %d: %s", __LINE__, #test); return 1; } } while (0)
int main(int argc, char **argv)
{
  NSAutoreleasePool *pool = [NSAutoreleasePool new];
  NSError *error = nil;
  NSString *path = [NSString stringWithUTF8String: argv[1]];
  AVAudioPlayer *player;
  CHECK([[AVAudioPlayer alloc] initWithContentsOfURL:
    [NSURL fileURLWithPath: @"/nonexistent/audio.mp3"] error: &error] == nil);
  CHECK(error != nil);
  error = nil;
  CHECK([[AVAudioPlayer alloc] initWithData: [@"invalid" dataUsingEncoding:
    NSUTF8StringEncoding] error: &error] == nil);
  CHECK(error != nil);
  player = [[AVAudioPlayer alloc] initWithContentsOfURL:
    [NSURL fileURLWithPath: path] error: &error];
  CHECK(player != nil);
  CHECK(fabs([player duration] - 1.0) < 0.1);
  if (argc > 2)
    {
      CHECK(![player prepareToPlay]);
      CHECK(![player play]);
      CHECK(![player isPlaying]);
      CHECK([player error] != nil);
      [player release];
      [pool drain];
      return 0;
    }
  CHECK([player prepareToPlay]);
  CHECK(![player isPlaying]);
  CHECK([player play]);
  [NSThread sleepForTimeInterval: 0.15];
  CHECK([player currentTime] > 0);
  [player pause];
  CHECK(![player isPlaying]);
  double paused = [player currentTime];
  [NSThread sleepForTimeInterval: 0.08];
  CHECK([player currentTime] == paused);
  [player setCurrentTime: -5]; CHECK([player currentTime] == 0);
  [player setCurrentTime: 99];
  CHECK(fabs([player currentTime] - [player duration]) < 0.0001);
  [player setCurrentTime: 0.5];
  CHECK(fabs([player currentTime] - 0.5) < 0.0001);
  [player setVolume: -1]; CHECK([player volume] == 0);
  [player setVolume: 2]; CHECK([player volume] == 1);
  CHECK([player play]);
  [NSThread sleepForTimeInterval: 0.7];
  CHECK(![player isPlaying]);
  CHECK([player play]); /* Finished playback restarts. */
  CHECK([player isPlaying]);
  [player stop];
  CHECK(![player isPlaying]);
  [player release];
  player = [[AVAudioPlayer alloc] initWithData: [NSData dataWithContentsOfFile: path]
    error: &error];
  CHECK(player != nil && [player data] != nil && [player url] == nil);
  [player setNumberOfLoops: 1];
  CHECK([player play]);
  [NSThread sleepForTimeInterval: 1.2];
  CHECK([player isPlaying]);
  [NSThread sleepForTimeInterval: 1.1];
  CHECK(![player isPlaying]);
  [player setNumberOfLoops: -1];
  CHECK([player play]);
  [NSThread sleepForTimeInterval: 1.2];
  CHECK([player isPlaying]);
  /* Releasing a playing player must close its callback before freeing PCM. */
  [player release];
  NSLog(@"PASS: AVAudioPlayer file/data, errors, progress, pause, seek, volume, completion, restart and loops");
  [pool drain];
  return 0;
}
