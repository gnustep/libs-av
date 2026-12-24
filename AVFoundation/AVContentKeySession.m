/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVContentKeySession.h>
#import <AVFoundation/AVContentKeyReportGroup.h>
#import <AVFoundation/AVContentKeyRequest.h>
#import <AVFoundation/AVPersistableContentKeyRequest.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)
NSString *const AVContentKeySystemFairPlayStreaming = @"com.apple.fps";

@implementation AVContentKeySession
@synthesize keySystem = _keySystem;
@synthesize delegate = _delegate;
@synthesize reportGroup = _reportGroup;
@synthesize expired = _expired;

- (id) init
{
  if ((self = [super init]))
    {
      _reportGroup = [AVContentKeyReportGroup new];
    }
  return self;
}

+ (id) contentKeySessionWithKeySystem: (NSString *)keySystem
{
  if (![keySystem length])
    return nil;
  AVContentKeySession *s = AUTORELEASE([self new]);
  s->_keySystem = [keySystem copy];
  return s;
}

- (AVContentKeyRequest *) processContentKeyRequestWithIdentifier: (id)identifier
                                             initializationData: (NSData *)data
                                                        options:
                                                          (NSDictionary *)options
{
  if (_expired || !_keySystem || (!identifier && ![data length]))
    return nil;
  Class cls = [[options objectForKey: @"persistable"] boolValue]
                ? [AVPersistableContentKeyRequest class]
                : [AVContentKeyRequest class];
  AVContentKeyRequest *request
    = AUTORELEASE([[cls alloc] initWithIdentifier: identifier
                               initializationData: data
                                          options: options]);
  [_reportGroup addContentKeyRequest: request];
  if ([_delegate respondsToSelector: @selector(contentKeySession:
                                      didProvideContentKeyRequest:)])
    [_delegate contentKeySession: self didProvideContentKeyRequest: request];
  return request;
}

- (void) expire
{
  [_reportGroup expire];
  _expired = YES;
}

- (void) dealloc
{
  [self expire];
  RELEASE(_keySystem);
  RELEASE(_reportGroup);
  DEALLOC
}

@end
#endif
