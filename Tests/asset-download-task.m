/* Copyright (C) 2026 Free Software Foundation, Inc.

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <Foundation/Foundation.h>
#import <AVFoundation/AVAssetDownloadTaskPrivate.h>
#import <AVFoundation/AVURLAsset.h>
#include <assert.h>

@interface CancelOnProgress : NSObject
{
  AVAssetDownloadTask *_task;
}

- (id) initWithTask: (AVAssetDownloadTask *)task;

@end

@implementation CancelOnProgress

- (id) initWithTask: (AVAssetDownloadTask *)task
{
  self = [super init];
  if (self != nil) _task = task;
  return self;
}

- (void) observeValueForKeyPath: (NSString *)keyPath ofObject: (id)object
                        change: (NSDictionary *)change context: (void *)context
{
  if ([object completedUnitCount] > 0)
    {
      /* Reenter from a progress observer while output is partially written. */
      assert([_task state] == NSURLSessionTaskStateRunning);
      [_task suspend];
      [_task cancel];
    }
}

@end

static void
waitForCompletion(AVAssetDownloadTask *task)
{
  NSDate *deadline;

  deadline = [NSDate dateWithTimeIntervalSinceNow: 5];
  while ([task state] != NSURLSessionTaskStateCompleted
    && [deadline timeIntervalSinceNow] > 0)
    {
      [NSThread sleepForTimeInterval: 0.001];
    }
  assert([task state] == NSURLSessionTaskStateCompleted);
}

static AVAssetDownloadTask *
makeTask(NSURL *source, NSString *destination, NSDictionary *options)
{
  AVURLAsset *asset;
  AVAssetDownloadTask *task;

  asset = [[AVURLAsset alloc] initWithURL: source options: nil];
  task = [[AVAssetDownloadTask alloc] _initWithURLAsset: asset
    destinationURL: [NSURL fileURLWithPath: destination] options: options];
  assert([task URLAsset] == asset);
  RELEASE(asset);
  return AUTORELEASE(task);
}

int
main(void)
{
  CREATE_AUTORELEASE_POOL(pool);
  NSString *directory;
  NSString *source;
  NSString *destination;
  NSData *data;
  NSMutableDictionary *options;
  NSFileManager *manager;
  AVAssetDownloadTask *task;
  AVAssetDownloadTask *other;
  AVAssetDownloadTask *copy;
  CancelOnProgress *observer;
  NSUInteger identifier;

  manager = [NSFileManager defaultManager];
  directory = [NSTemporaryDirectory() stringByAppendingPathComponent:
    [[NSProcessInfo processInfo] globallyUniqueString]];
  assert([manager createDirectoryAtPath: directory
           withIntermediateDirectories: YES attributes: nil error: NULL]);
  source = [directory stringByAppendingPathComponent: @"source.bin"];
  destination = [directory stringByAppendingPathComponent: @"copy.bin"];
  data = [NSMutableData dataWithLength: 1024 * 1024];
  assert([data writeToFile: source atomically: YES]);
  options = [NSMutableDictionary dictionaryWithObject: @"value" forKey: @"key"];
  task = makeTask([NSURL fileURLWithPath: source], destination, options);
  [options removeAllObjects];
  assert([task isKindOfClass: [NSURLSessionTask class]]);
  assert([task state] == NSURLSessionTaskStateSuspended);
  assert([task error] == nil);
  assert([task countOfBytesReceived] == 0);
  assert([task countOfBytesExpectedToReceive]
    == NSURLSessionTransferSizeUnknown);
  assert([[[task options] objectForKey: @"key"] isEqual: @"value"]);
  assert([[task loadedTimeRanges] count] == 0);
  assert([task progress] != nil);
  assert(![manager fileExistsAtPath: destination]);
  other = makeTask([NSURL fileURLWithPath: source], destination, nil);
  observer = [[CancelOnProgress alloc] initWithTask: other];
  [[other progress] addObserver: observer forKeyPath: @"completedUnitCount"
    options: 0 context: NULL];
  [other resume];
  waitForCompletion(other);
  [[other progress] removeObserver: observer forKeyPath: @"completedUnitCount"];
  RELEASE(observer);
  assert([[other error] code] == NSURLErrorCancelled);
  assert([other countOfBytesReceived] > 0);
  assert([other countOfBytesReceived] < [data length]);
  assert(![manager fileExistsAtPath: destination]);
  identifier = [task taskIdentifier];
  copy = [task copy];
  assert(copy == task);
  RELEASE(copy);
  [task suspend];
  [task resume];
  assert([task state] == NSURLSessionTaskStateSuspended);
  [task resume];
  waitForCompletion(task);
  assert([task error] == nil);
  assert([task countOfBytesReceived] == [data length]);
  assert([task countOfBytesExpectedToReceive] == [data length]);
  assert([[task progress] completedUnitCount] == [data length]);
  assert([[NSData dataWithContentsOfFile: destination] isEqual: data]);
  [task cancel];
  [task resume];
  [task suspend];
  assert([task state] == NSURLSessionTaskStateCompleted);
  assert([task error] == nil);

  /* Existing files, including the source itself, must never be overwritten. */
  other = makeTask([NSURL fileURLWithPath: source], destination, nil);
  assert([other taskIdentifier] != identifier);
  [other resume];
  waitForCompletion(other);
  assert([other error] != nil);
  assert([[NSData dataWithContentsOfFile: destination] isEqual: data]);
  other = makeTask([NSURL fileURLWithPath: source], source, nil);
  [other resume];
  waitForCompletion(other);
  assert([other error] != nil);
  assert([[NSData dataWithContentsOfFile: source] isEqual: data]);

  assert([manager removeItemAtPath: destination error: NULL]);
  other = makeTask([NSURL fileURLWithPath: source], destination, nil);
  [other cancel];
  [other resume];
  waitForCompletion(other);
  assert([[other error] code] == NSURLErrorCancelled);
  assert(![manager fileExistsAtPath: destination]);
  other = makeTask([NSURL URLWithString: @"https://example.invalid/media.m3u8"],
    destination, nil);
  [other resume];
  waitForCompletion(other);
  assert([[other error] code] == NSURLErrorUnsupportedURL);
  assert(![manager fileExistsAtPath: destination]);
  other = makeTask([NSURL fileURLWithPath: directory], destination, nil);
  [other resume];
  waitForCompletion(other);
  assert([[other error] code] == NSURLErrorFileIsDirectory);
  assert([manager removeItemAtPath: source error: NULL]);
  other = makeTask([NSURL fileURLWithPath: source], destination, nil);
  [other resume];
  waitForCompletion(other);
  assert([[other error] code] == NSURLErrorFileDoesNotExist);
  assert([[manager contentsOfDirectoryAtPath: directory error: NULL] count]
    == 0);
  assert([manager removeItemAtPath: directory error: NULL]);
  RELEASE(pool);
  return 0;
}

