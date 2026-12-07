/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import "AVAssetDownloadTaskPrivate.h"
#import <AVFoundation/AVURLAsset.h>
#import <Foundation/NSData.h>
#import <Foundation/NSError.h>
#import <Foundation/NSException.h>
#import <Foundation/NSFileManager.h>
#import <Foundation/NSLock.h>
#import <Foundation/NSProcessInfo.h>
#import <Foundation/NSStream.h>
#import <Foundation/NSThread.h>
#import <Foundation/NSURLError.h>
#import <Foundation/NSValue.h>
#import <Foundation/FoundationErrors.h>
#import <AVFoundation/AVAssetDownloadURLSession.h>

#if GS_HAVE_NSURLSESSION
#if OS_API_VERSION(MAC_OS_X_VERSION_10_9, GS_API_LATEST)

NSString * const AVAssetDownloadTaskMinimumRequiredMediaBitrateKey =
  @"AVAssetDownloadTaskMinimumRequiredMediaBitrateKey";
NSString * const AVAssetDownloadTaskMinimumRequiredPresentationSizeKey =
  @"AVAssetDownloadTaskMinimumRequiredPresentationSizeKey";
NSString * const AVAssetDownloadTaskMediaSelectionKey =
  @"AVAssetDownloadTaskMediaSelectionKey";
NSString * const AVAssetDownloadTaskMediaSelectionPrefersMultichannelKey =
  @"AVAssetDownloadTaskMediaSelectionPrefersMultichannelKey";
NSString * const AVAssetDownloadTaskPrefersLosslessAudioKey =
  @"AVAssetDownloadTaskPrefersLosslessAudioKey";
NSString * const AVAssetDownloadTaskPrefersHDRKey =
  @"AVAssetDownloadTaskPrefersHDRKey";

static NSError *
AVDownloadError(NSInteger code)
{
  return [NSError errorWithDomain: NSURLErrorDomain code: code userInfo: nil];
}

@interface AVAssetDownloadTask (Worker)

- (void) _downloadMain;
- (BOOL) _waitUntilRunning;
- (void) _notifyDownloadCompletion;

@end

@interface AVAssetDownloadURLSession (TaskCompletion)

- (void) _assetDownloadTaskDidComplete: (AVAssetDownloadTask *)task;

@end

@implementation AVAssetDownloadTask

- (id) init
{
  static NSUInteger nextIdentifier = 0;

  self = [super init];
  if (self != nil)
    {
      _downloadCondition = [[NSCondition alloc] init];
      _downloadProgress = [[NSProgress alloc] initWithParent: nil
                                                  userInfo: nil];
      [_downloadProgress setTotalUnitCount: -1];
      [_downloadProgress setCancellable: NO];
      [_downloadProgress setPausable: NO];
      _downloadBytesExpected = NSURLSessionTransferSizeUnknown;
      _downloadState = NSURLSessionTaskStateSuspended;
      _downloadSuspendCount = 1;
      @synchronized ([AVAssetDownloadTask class])
        {
          _downloadIdentifier = ++nextIdentifier;
        }
    }
  return self;
}

- (id) _initWithURLAsset: (AVURLAsset *)asset
         destinationURL: (NSURL *)destinationURL
                options: (NSDictionary *)options
{
  self = [self init];
  if (self != nil)
    {
      if ([asset URL] == nil || ![destinationURL isFileURL])
        {
          RELEASE(self);
          [NSException raise: NSInvalidArgumentException
                      format: @"An asset and file destination are required"];
          return nil;
        }
      ASSIGN(_downloadAsset, asset);
      ASSIGNCOPY(_downloadDestination, destinationURL);
      ASSIGNCOPY(_downloadOptions, options);
    }
  return self;
}

- (void) dealloc
{
  RELEASE(_downloadAsset);
  RELEASE(_downloadDestination);
  RELEASE(_downloadOptions);
  RELEASE(_downloadCondition);
  RELEASE(_downloadProgress);
  RELEASE(_downloadError);
  RELEASE(_downloadSession);
  DEALLOC
}

- (void) _setDownloadSession: (id)session
{
  ASSIGN(_downloadSession, session);
}

- (void) _notifyDownloadCompletion
{
  id session;

  [_downloadCondition lock];
  session = RETAIN(_downloadSession);
  DESTROY(_downloadSession);
  [_downloadCondition unlock];
  [session _assetDownloadTaskDidComplete: self];
  RELEASE(session);
}

- (id) copyWithZone: (NSZone *)zone
{
  /* A task has identity and a single transfer, even when copied. */
  return RETAIN(self);
}

- (AVURLAsset *) URLAsset
{
  return _downloadAsset;
}

- (NSURL *) destinationURL
{
  return _downloadDestination;
}

- (NSDictionary *) options
{
  return _downloadOptions;
}

- (NSArray *) loadedTimeRanges
{
  /* Byte progress alone cannot establish playable media time ranges. */
  return [NSArray array];
}

- (NSUInteger) taskIdentifier
{
  return _downloadIdentifier;
}

- (NSProgress *) progress
{
  return _downloadProgress;
}

- (NSURLSessionTaskState) state
{
  NSURLSessionTaskState state;

  [_downloadCondition lock];
  state = _downloadState;
  [_downloadCondition unlock];
  return state;
}

- (NSError *) error
{
  NSError *error;

  [_downloadCondition lock];
  error = AUTORELEASE(RETAIN(_downloadError));
  [_downloadCondition unlock];
  return error;
}

- (int64_t) countOfBytesReceived
{
  int64_t count;

  [_downloadCondition lock];
  count = _downloadBytesReceived;
  [_downloadCondition unlock];
  return count;
}

- (int64_t) countOfBytesExpectedToReceive
{
  int64_t count;

  [_downloadCondition lock];
  count = _downloadBytesExpected;
  [_downloadCondition unlock];
  return count;
}

- (int64_t) countOfBytesSent
{
  return 0;
}

- (int64_t) countOfBytesExpectedToSend
{
  return 0;
}

- (void) resume
{
  [_downloadCondition lock];
  if (_downloadState == NSURLSessionTaskStateSuspended)
    {
      if (--_downloadSuspendCount == 0)
        {
          _downloadState = NSURLSessionTaskStateRunning;
          if (!_downloadWorkerStarted)
            {
              _downloadWorkerStarted = YES;
              [NSThread detachNewThreadSelector: @selector(_downloadMain)
                                      toTarget: self withObject: nil];
            }
          [_downloadCondition broadcast];
        }
    }
  [_downloadCondition unlock];
}

- (void) suspend
{
  [_downloadCondition lock];
  if (_downloadState == NSURLSessionTaskStateRunning
    || _downloadState == NSURLSessionTaskStateSuspended)
    {
      ++_downloadSuspendCount;
      _downloadState = NSURLSessionTaskStateSuspended;
    }
  [_downloadCondition unlock];
}

- (void) cancel
{
  BOOL completed = NO;

  [_downloadCondition lock];
  if (_downloadState != NSURLSessionTaskStateCompleted
    && _downloadState != NSURLSessionTaskStateCanceling)
    {
      ASSIGN(_downloadError, AVDownloadError(NSURLErrorCancelled));
      _downloadState = _downloadWorkerStarted
        ? NSURLSessionTaskStateCanceling : NSURLSessionTaskStateCompleted;
      completed = !_downloadWorkerStarted;
      [_downloadCondition broadcast];
    }
  [_downloadCondition unlock];
  if (completed) [self _notifyDownloadCompletion];
}

- (BOOL) _waitUntilRunning
{
  BOOL running;

  [_downloadCondition lock];
  while (_downloadState == NSURLSessionTaskStateSuspended)
    {
      [_downloadCondition wait];
    }
  running = (_downloadState == NSURLSessionTaskStateRunning);
  [_downloadCondition unlock];
  return running;
}

- (void) _downloadMain
{
  CREATE_AUTORELEASE_POOL(pool);
  NSFileManager *manager;
  NSURL *sourceURL;
  NSString *sourcePath;
  NSString *destinationPath;
  NSString *temporaryPath;
  NSDictionary *attributes;
  NSInputStream *input;
  NSOutputStream *output;
  NSError *failure;
  unsigned char buffer[65536];
  BOOL temporaryCreated;

  manager = [NSFileManager defaultManager];
  sourceURL = [_downloadAsset URL];
  sourcePath = [sourceURL path];
  destinationPath = [_downloadDestination path];
  temporaryPath = nil;
  input = nil;
  output = nil;
  failure = nil;
  temporaryCreated = NO;

  if (sourceURL == nil || destinationPath == nil)
    {
      failure = AVDownloadError(NSURLErrorBadURL);
    }
  else if (![sourceURL isFileURL]
    || [[[sourcePath pathExtension] lowercaseString] isEqual: @"m3u8"]
    || [[[sourcePath pathExtension] lowercaseString] isEqual: @"m3u"])
    {
      failure = AVDownloadError(NSURLErrorUnsupportedURL);
    }
  else
    {
      attributes = [manager fileAttributesAtPath: sourcePath traverseLink: YES];
      if (attributes == nil)
        {
          failure = AVDownloadError(NSURLErrorFileDoesNotExist);
        }
      else if (![[attributes objectForKey: NSFileType]
                   isEqual: NSFileTypeRegular])
        {
          failure = AVDownloadError(NSURLErrorFileIsDirectory);
        }
      else if (![manager isReadableFileAtPath: sourcePath])
        {
          failure = AVDownloadError(NSURLErrorNoPermissionsToReadFile);
        }
      else
        {
          [_downloadCondition lock];
          _downloadBytesExpected =
            [[attributes objectForKey: NSFileSize] longLongValue];
          [_downloadCondition unlock];
          [_downloadProgress setTotalUnitCount: _downloadBytesExpected];
        }
    }

  if (failure == nil && [self _waitUntilRunning])
    {
      /* Stage beside the destination so publishing is on the same volume.
       * Never remove or overwrite a pre-existing destination.
       */
      temporaryPath = [[destinationPath stringByDeletingLastPathComponent]
        stringByAppendingPathComponent: [NSString stringWithFormat:
          @".avdownload-%@",
          [[NSProcessInfo processInfo] globallyUniqueString]]];
      temporaryCreated = [manager createFileAtPath: temporaryPath
                                         contents: nil attributes: nil];
      if (!temporaryCreated)
        {
          failure = AVDownloadError(NSURLErrorCannotCreateFile);
        }
      else
        {
          input = [NSInputStream inputStreamWithFileAtPath: sourcePath];
          output = [NSOutputStream outputStreamToFileAtPath: temporaryPath
                                                   append: NO];
          [input open];
          [output open];
        }
    }

  while (failure == nil && input != nil && [self _waitUntilRunning])
    {
      NSInteger count;
      NSInteger offset;

      count = [input read: buffer maxLength: sizeof(buffer)];
      if (count < 0)
        {
          failure = [input streamError];
          if (failure == nil)
            {
              failure = AVDownloadError(NSURLErrorCannotOpenFile);
            }
          break;
        }
      if (count == 0)
        {
          break;
        }
      offset = 0;
      while (offset < count && [self _waitUntilRunning])
        {
          NSInteger written;

          written = [output write: buffer + offset maxLength: count - offset];
          if (written <= 0)
            {
              failure = [output streamError];
              if (failure == nil)
                {
                  failure = AVDownloadError(NSURLErrorCannotWriteToFile);
                }
              break;
            }
          offset += written;
          [_downloadCondition lock];
          _downloadBytesReceived += written;
          [_downloadCondition unlock];
          [_downloadProgress setCompletedUnitCount: _downloadBytesReceived];
        }
    }
  [input close];
  [output close];

  if (failure == nil)
    {
      [self _waitUntilRunning];
    }
  [_downloadCondition lock];
  while (failure == nil && _downloadState == NSURLSessionTaskStateSuspended)
    {
      [_downloadCondition wait];
    }
  if (_downloadState != NSURLSessionTaskStateCanceling)
    {
      if (failure == nil)
        {
          if ([manager fileExistsAtPath: destinationPath])
            {
              failure = [NSError errorWithDomain: NSCocoaErrorDomain
                code: NSFileWriteFileExistsError userInfo: nil];
            }
          else if (_downloadBytesReceived != _downloadBytesExpected)
            {
              failure = [NSError errorWithDomain: NSCocoaErrorDomain
                code: NSFileReadUnknownError userInfo: nil];
            }
          else if (![manager moveItemAtPath: temporaryPath
                                     toPath: destinationPath error: &failure]
            && failure == nil)
            {
              failure = AVDownloadError(NSURLErrorCannotMoveFile);
            }
        }
      ASSIGN(_downloadError, failure);
    }
  if (temporaryCreated)
    {
      [manager removeItemAtPath: temporaryPath error: NULL];
    }
  _downloadState = NSURLSessionTaskStateCompleted;
  [_downloadCondition broadcast];
  [_downloadCondition unlock];
  [self _notifyDownloadCompletion];
  RELEASE(pool);
}

@end

#endif
#endif
