/* Copyright (C) 2026 Free Software Foundation, Inc.

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <Foundation/Foundation.h>
#import <AVFoundation/AVFoundation.h>
#include <assert.h>

@interface DownloadObserver : NSObject <AVAssetDownloadDelegate>
{
  NSCondition *_condition;
  NSUInteger _completed;
  NSUInteger _downloaded;
  NSUInteger _cancelled;
  NSUInteger _selections;
  BOOL _invalidated;
}

- (void) waitForInvalidation;

@end

@implementation DownloadObserver

- (id) init
{
  self = [super init];
  if (self != nil) _condition = [[NSCondition alloc] init];
  return self;
}

- (void) dealloc
{
  RELEASE(_condition);
  DEALLOC
}

- (void) URLSession: (NSURLSession *)session
 assetDownloadTask: (AVAssetDownloadTask *)task
 didFinishDownloadingToURL: (NSURL *)location
{
  assert([[NSFileManager defaultManager] fileExistsAtPath: [location path]]);
  [_condition lock];
  ++_downloaded;
  [_condition unlock];
}

- (void) URLSession: (NSURLSession *)session
 aggregateAssetDownloadTask: (AVAggregateAssetDownloadTask *)task
 didCompleteForMediaSelection: (AVMediaSelection *)selection
{
  assert([selection asset] == [task URLAsset]);
  [_condition lock];
  ++_selections;
  [_condition unlock];
}

- (void) URLSession: (NSURLSession *)session task: (NSURLSessionTask *)task
 didCompleteWithError: (NSError *)error
{
  assert([task state] == NSURLSessionTaskStateCompleted);
  [_condition lock];
  ++_completed;
  if ([error code] == NSURLErrorCancelled) ++_cancelled;
  else assert(error == nil);
  [_condition unlock];
}

- (void) URLSession: (NSURLSession *)session
 didBecomeInvalidWithError: (NSError *)error
{
  assert(error == nil);
  [_condition lock];
  _invalidated = YES;
  [_condition broadcast];
  [_condition unlock];
}

- (void) waitForInvalidation
{
  NSDate *deadline;

  deadline = [NSDate dateWithTimeIntervalSinceNow: 5];
  [_condition lock];
  while (!_invalidated && [deadline timeIntervalSinceNow] > 0)
    [_condition waitUntilDate: deadline];
  assert(_invalidated);
  assert(_completed == 3);
  assert(_downloaded == 2);
  assert(_cancelled == 1);
  assert(_selections == 2);
  [_condition unlock];
}

@end

int
main(void)
{
  CREATE_AUTORELEASE_POOL(pool);
  NSFileManager *manager;
  NSString *directory;
  NSString *source;
  NSString *destination;
  NSString *cancelledDestination;
  AVURLAsset *asset;
  AVAssetDownloadURLSession *session;
  AVAssetDownloadTask *task;
  AVAssetDownloadTask *cancelled;
  DownloadObserver *observer;
  NSData *data;

  manager = [NSFileManager defaultManager];
  directory = [NSTemporaryDirectory() stringByAppendingPathComponent:
    [[NSProcessInfo processInfo] globallyUniqueString]];
  assert([manager createDirectoryAtPath: directory
    withIntermediateDirectories: YES attributes: nil error: NULL]);
  source = [directory stringByAppendingPathComponent: @"source.bin"];
  destination = [directory stringByAppendingPathComponent: @"copy.bin"];
  cancelledDestination = [directory stringByAppendingPathComponent: @"cancel"];
  data = [NSData dataWithBytes: "media bytes" length: 11];
  assert([data writeToFile: source atomically: YES]);
  asset = [[AVURLAsset alloc] initWithURL: [NSURL fileURLWithPath: source]
    options: nil];
  observer = [[DownloadObserver alloc] init];
  session = [AVAssetDownloadURLSession sessionWithConfiguration:
    [NSURLSessionConfiguration defaultSessionConfiguration]
    assetDownloadDelegate: observer delegateQueue: nil];
  task = [session assetDownloadTaskWithURLAsset: asset destinationURL:
    [NSURL fileURLWithPath: destination] options: nil];
  cancelled = [session assetDownloadTaskWithURLAsset: asset destinationURL:
    [NSURL fileURLWithPath: cancelledDestination] options: nil];
  AVMediaSelection *selection = [[AVMediaSelection alloc] initWithAsset: asset];
  AVMediaSelection *other = AUTORELEASE([[AVMediaSelection alloc]
    initWithAsset: asset]);
  NSArray *selections = [NSArray arrayWithObjects: selection, other, nil];
  AVAggregateAssetDownloadTask *aggregate = [session
    aggregateAssetDownloadTaskWithURLAsset: asset mediaSelections: selections
    assetTitle: @"local" assetArtworkData: nil options: nil];
  assert([[aggregate mediaSelections] isEqual: selections]);
  assert([aggregate state] == NSURLSessionTaskStateSuspended);
  assert([[session allTasks] count] == 3);
  RELEASE(selection);
  [aggregate resume];
  [cancelled cancel];
  [task resume];
  [session finishTasksAndInvalidate];
  [observer waitForInvalidation];
  assert([[session allTasks] count] == 0);
  assert([session assetDownloadTaskWithURLAsset: asset destinationURL:
    [NSURL fileURLWithPath: destination] options: nil] == nil);
  assert([[NSData dataWithContentsOfFile: destination] isEqual: data]);
  assert(![manager fileExistsAtPath: cancelledDestination]);
  NSString *copy = [[aggregate destinationURL] path];
  assert([[NSData dataWithContentsOfFile: copy] isEqual: data]);
  assert([manager removeItemAtPath: copy error: NULL]);
  assert([manager removeItemAtPath: directory error: NULL]);
  RELEASE(observer);
  RELEASE(asset);
  RELEASE(pool);
  return 0;
}

