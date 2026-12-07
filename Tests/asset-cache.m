/* Copyright (C) 2026 Free Software Foundation, Inc.

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <Foundation/Foundation.h>
#import <AVFoundation/AVAssetCache.h>
#import <AVFoundation/AVURLAsset.h>
#import <AVFoundation/AVMediaSelectionGroup.h>
#include <assert.h>

int
main(void)
{
  CREATE_AUTORELEASE_POOL(pool);
  AVAssetCache *cache;
  AVURLAsset *asset;
  AVMediaSelectionGroup *group;
  NSString *directory;
  NSString *path;
  NSFileManager *manager;
  /* A mono, 8-bit PCM WAV containing eight samples at 8 kHz. */
  const unsigned char wave[] = {
    'R', 'I', 'F', 'F', 44, 0, 0, 0, 'W', 'A', 'V', 'E',
    'f', 'm', 't', ' ', 16, 0, 0, 0, 1, 0, 1, 0,
    64, 31, 0, 0, 64, 31, 0, 0, 1, 0, 8, 0,
    'd', 'a', 't', 'a', 8, 0, 0, 0,
    128, 128, 128, 128, 128, 128, 128, 128
  };

  cache = [[AVAssetCache alloc] init];
  group = [[AVMediaSelectionGroup alloc] init];
  assert(![cache isPlayableOffline]);
  assert([cache mediaSelectionOptionsInMediaSelectionGroup: nil] != nil);
  assert([[cache mediaSelectionOptionsInMediaSelectionGroup: group] count]
    == 0);
  RELEASE(cache);

  manager = [NSFileManager defaultManager];
  directory = [NSTemporaryDirectory() stringByAppendingPathComponent:
    [[NSProcessInfo processInfo] globallyUniqueString]];
  assert([manager createDirectoryAtPath: directory
           withIntermediateDirectories: YES attributes: nil error: NULL]);
  path = [directory stringByAppendingPathComponent: @"audio.wav"];
  assert([[NSData dataWithBytes: wave length: sizeof(wave)]
    writeToFile: path atomically: YES]);
  asset = [[AVURLAsset alloc] initWithURL: [NSURL fileURLWithPath: path]
                                options: nil];
  cache = RETAIN([asset assetCache]);
  assert(cache != nil);
  assert(cache == [asset assetCache]);
  assert([cache isPlayableOffline]);
  assert([[cache mediaSelectionOptionsInMediaSelectionGroup: group] count]
    == 0);
  RELEASE(asset);
  assert([cache isPlayableOffline]);
  assert([[NSData data] writeToFile: path atomically: YES]);
  assert(![cache isPlayableOffline]);
  assert([manager removeItemAtPath: path error: NULL]);
  assert(![cache isPlayableOffline]);
  RELEASE(cache);

  asset = [[AVURLAsset alloc] initWithURL: [NSURL fileURLWithPath: path]
                                options: nil];
  assert([asset assetCache] == nil);
  RELEASE(asset);
  asset = [[AVURLAsset alloc] initWithURL: [NSURL fileURLWithPath: directory]
                                options: nil];
  assert([asset assetCache] == nil);
  RELEASE(asset);
  asset = [[AVURLAsset alloc] initWithURL:
    [NSURL URLWithString: @"https://example.invalid/audio.m3u8"] options: nil];
  assert([asset assetCache] == nil);
  RELEASE(asset);
  assert([manager removeItemAtPath: directory error: NULL]);
  RELEASE(group);
  RELEASE(pool);
  return 0;
}

