/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVAssetDownloadURLSession.h>
#import <AVFoundation/AVURLAsset.h>
#import <AVFoundation/AVMediaSelection.h>
#import "AVAssetDownloadTaskPrivate.h"
#import "AVAssetDownloadConfigurationPrivate.h"
#import <Foundation/Foundation.h>

#if GS_HAVE_NSURLSESSION
#if OS_API_VERSION(MAC_OS_X_VERSION_10_9, GS_API_LATEST)

@interface AVAssetDownloadURLSession (Private)

- (void) _assetDownloadTaskDidComplete: (AVAssetDownloadTask *)task;
- (void) _deliverCompletion: (AVAssetDownloadTask *)task;
- (void) _deliverInvalidation;

@end

@implementation AVAssetDownloadURLSession

- (id) init
{
  self = [super init];
  if (self != nil)
    {
      _assetTasks = [[NSMutableArray alloc] init];
      _assetDelegateQueue = [[NSOperationQueue alloc] init];
      [_assetDelegateQueue setMaxConcurrentOperationCount: 1];
      ASSIGNCOPY(_assetConfiguration,
        [NSURLSessionConfiguration defaultSessionConfiguration]);
    }
  return self;
}

+ (id) sessionWithConfiguration: (NSURLSessionConfiguration *)configuration
         assetDownloadDelegate: (id<AVAssetDownloadDelegate>)delegate
                 delegateQueue: (NSOperationQueue *)queue
{
  AVAssetDownloadURLSession *session;

  if (configuration == nil)
    {
      [NSException raise: NSInvalidArgumentException
                  format: @"A session configuration is required"];
    }
  session = AUTORELEASE([[self alloc] init]);
  ASSIGNCOPY(session->_assetConfiguration, configuration);
  ASSIGN(session->_assetDelegate, delegate);
  if (queue != nil) ASSIGN(session->_assetDelegateQueue, queue);
  return session;
}

- (void) dealloc
{
  RELEASE(_assetConfiguration);
  RELEASE(_assetDelegate);
  RELEASE(_assetDelegateQueue);
  RELEASE(_assetTasks);
  RELEASE(_assetSessionDescription);
  DEALLOC
}

- (NSURLSessionConfiguration *) configuration
{
  return AUTORELEASE([_assetConfiguration copy]);
}

- (id) delegate
{
  @synchronized (self)
    {
      return AUTORELEASE(RETAIN(_assetDelegate));
    }
}

- (NSOperationQueue *) delegateQueue
{
  return _assetDelegateQueue;
}

- (NSString *) sessionDescription
{
  return _assetSessionDescription;
}

- (void) setSessionDescription: (NSString *)description
{
  ASSIGNCOPY(_assetSessionDescription, description);
}

- (NSArray *) allTasks
{
  @synchronized (self)
    {
      return AUTORELEASE([_assetTasks copy]);
    }
}

- (AVAssetDownloadTask *) assetDownloadTaskWithURLAsset: (AVURLAsset *)asset
                                      destinationURL: (NSURL *)destinationURL
                                             options: (NSDictionary *)options
{
  return [self _taskOfClass: [AVAssetDownloadTask class] asset: asset
    destination: destinationURL options: options];
}

- (id) _taskOfClass: (Class)taskClass asset: (AVURLAsset *)asset
        destination: (NSURL *)destinationURL options: (NSDictionary *)options
{
  AVAssetDownloadTask *task;

  @synchronized (self)
    {
      if (_assetInvalidating) return nil;
      task = AUTORELEASE([[taskClass alloc]
        _initWithURLAsset: asset destinationURL: destinationURL
        options: options]);
      [task _setDownloadSession: self];
      [_assetTasks addObject: task];
    }
  return task;
}

- (AVAssetDownloadTask *) assetDownloadTaskWithURLAsset: (AVURLAsset *)asset
                                          assetTitle: (NSString *)title
                                    assetArtworkData: (NSData *)artwork
                                             options: (NSDictionary *)options
{
  return [self _taskForAsset: asset selections: nil title: title
    artwork: artwork options: options];
}

- (AVAggregateAssetDownloadTask *) aggregateAssetDownloadTaskWithURLAsset: (AVURLAsset *)asset
    mediaSelections: (NSArray *)selections
         assetTitle: (NSString *)title
   assetArtworkData: (NSData *)artwork
            options: (NSDictionary *)options
{
  if (![selections count] || ![[asset URL] isFileURL]) return nil;
  for (AVMediaSelection *selection in selections)
    if (![selection isKindOfClass: [AVMediaSelection class]]
        || [selection asset] != asset) return nil;
  return [self _taskForAsset: asset selections: selections title: title
    artwork: artwork options: options];
}

- (id) _taskForAsset: (AVURLAsset *)asset selections: (NSArray *)selections
               title: (NSString *)title artwork: (NSData *)artwork
             options: (NSDictionary *)options
{
  NSString *directory;
  NSString *filename;
  AVAssetDownloadTask *task;
  NSMutableDictionary *storedOptions;

  if (title == nil || [asset URL] == nil) return nil;
  directory = [NSHomeDirectory() stringByAppendingPathComponent:
    @"GNUstep/Library/Caches/AVFoundation/Downloads"];
  if (![[NSFileManager defaultManager] createDirectoryAtPath: directory
        withIntermediateDirectories: YES attributes: nil error: NULL])
    {
      return nil;
    }
  filename = [[NSProcessInfo processInfo] globallyUniqueString];
  if ([[[asset URL] pathExtension] length] > 0)
    filename = [filename stringByAppendingPathExtension:
      [[asset URL] pathExtension]];
  storedOptions = [NSMutableDictionary dictionaryWithDictionary:
    options == nil ? [NSDictionary dictionary] : options];
  if (artwork != nil)
    [storedOptions setObject: AUTORELEASE([artwork copy])
                      forKey: @"GNUstepAssetArtworkData"];
  if (selections)
    [storedOptions setObject: AUTORELEASE([selections copy])
                      forKey: @"GNUstepMediaSelections"];
  task = [self _taskOfClass: selections ? [AVAggregateAssetDownloadTask class]
    : [AVAssetDownloadTask class] asset: asset destination:
    [NSURL fileURLWithPath:
      [directory stringByAppendingPathComponent: filename]]
    options: storedOptions];
  [task setTaskDescription: title];
  return task;
}

- (AVAssetDownloadTask *) assetDownloadTaskWithConfiguration:
  (AVAssetDownloadConfiguration *)configuration
{
  /* Selection-specific transfers require a media download backend. */
  AVAssetDownloadContentConfiguration *primary;
  NSEnumerator *enumerator;
  AVAssetDownloadContentConfiguration *auxiliary;

  if (configuration == nil) return nil;
  primary = [configuration primaryContentConfiguration];
  if ([[primary variantQualifiers] count] != 0
    || [[primary mediaSelections] count] != 0
    || [configuration downloadsInterstitialAssets]) return nil;
  enumerator = [[configuration auxiliaryContentConfigurations]
    objectEnumerator];
  while ((auxiliary = [enumerator nextObject]) != nil)
    {
      if ([[auxiliary variantQualifiers] count] != 0
        || [[auxiliary mediaSelections] count] != 0) return nil;
    }
  return [self assetDownloadTaskWithURLAsset:
    [configuration _downloadAsset]
    assetTitle: [configuration _downloadTitle]
    assetArtworkData: [configuration artworkData] options: nil];
}

- (void) _assetDownloadTaskDidComplete: (AVAssetDownloadTask *)task
{
  NSInvocationOperation *operation;

  operation = [[NSInvocationOperation alloc] initWithTarget: self
    selector: @selector(_deliverCompletion:) object: task];
  [_assetDelegateQueue addOperation: operation];
  RELEASE(operation);
}

- (void) _deliverCompletion: (AVAssetDownloadTask *)task
{
  id delegate;

  delegate = [task delegate];
  if (delegate == nil) delegate = _assetDelegate;
  if ([task error] == nil && [_assetDelegate respondsToSelector:
    @selector(URLSession:assetDownloadTask:didFinishDownloadingToURL:)])
    {
      [_assetDelegate URLSession: self assetDownloadTask: task
        didFinishDownloadingToURL: [task destinationURL]];
    }
  if (![task error] && [task isKindOfClass: [AVAggregateAssetDownloadTask class]]
    && [_assetDelegate respondsToSelector:
      @selector(URLSession:aggregateAssetDownloadTask:didCompleteForMediaSelection:)])
    {
      AVAggregateAssetDownloadTask *aggregate = (AVAggregateAssetDownloadTask *)task;
      for (AVMediaSelection *selection in [aggregate mediaSelections])
        [_assetDelegate URLSession: self aggregateAssetDownloadTask: aggregate
          didCompleteForMediaSelection: selection];
    }
  if ([delegate respondsToSelector:
    @selector(URLSession:task:didCompleteWithError:)])
    {
      [delegate URLSession: self task: task didCompleteWithError: [task error]];
    }
  @synchronized (self)
    {
      [_assetTasks removeObjectIdenticalTo: task];
    }
  [self _deliverInvalidation];
}

- (void) _deliverInvalidation
{
  BOOL notify = NO;
  id delegate = nil;

  @synchronized (self)
    {
      if (_assetInvalidating && !_assetInvalidationSent
        && [_assetTasks count] == 0)
        {
          _assetInvalidationSent = YES;
          notify = YES;
          delegate = RETAIN(_assetDelegate);
          DESTROY(_assetDelegate);
        }
    }
  if (notify && [delegate respondsToSelector:
    @selector(URLSession:didBecomeInvalidWithError:)])
    {
      [delegate URLSession: self didBecomeInvalidWithError: nil];
    }
  RELEASE(delegate);
}

- (void) finishTasksAndInvalidate
{
  NSInvocationOperation *operation;

  @synchronized (self)
    {
      _assetInvalidating = YES;
    }
  operation = [[NSInvocationOperation alloc] initWithTarget: self
    selector: @selector(_deliverInvalidation) object: nil];
  [_assetDelegateQueue addOperation: operation];
  RELEASE(operation);
}

- (void) invalidateAndCancel
{
  NSEnumerator *enumerator;
  AVAssetDownloadTask *task;

  @synchronized (self)
    {
      _assetInvalidating = YES;
      enumerator = [[self allTasks] objectEnumerator];
    }
  while ((task = [enumerator nextObject]) != nil) [task cancel];
  [self finishTasksAndInvalidate];
}

@end

#endif
#endif
