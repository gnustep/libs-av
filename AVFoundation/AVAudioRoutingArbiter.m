/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVAudioRoutingArbiter.h>
#import <AVFoundation/AVAudioSession.h>
#import "GSAVMediaBackendPrivate.h"
#ifdef AVFOUNDATION_HAVE_SDL
#include <SDL.h>
#endif

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)
static AVAudioRoutingArbiter *owner;

@implementation AVAudioRoutingArbiter
@synthesize participating = _participating;

+ (id) sharedInstance
{
  static id instance = nil;
  @synchronized(self)
  {
    if (!instance)
      instance = [self new];
  }
  return instance;
}

- (BOOL) beginArbitrationWithCategory: (NSString *)category error: (NSError **)error
{
  @synchronized([AVAudioRoutingArbiter class])
  {
    if (owner && owner != self)
      {
        if (error)
          *error = GSAVMediaError(@"Audio route in use", 0);
        return NO;
      }
    AVAudioSession *s = [AVAudioSession sharedInstance];
    if (![s setCategory: category error: error] || ![s setActive: YES error: error])
      return NO;
    owner = self;
    _participating = YES;
    return YES;
  }
}

- (void) leaveArbitration
{
  @synchronized([AVAudioRoutingArbiter class])
  {
    if (owner == self)
      {
        owner = nil;
        _participating = NO;
        [[AVAudioSession sharedInstance] setActive: NO error: NULL];
      }
  }
}

- (void) dealloc
{
  [self leaveArbitration];
  DEALLOC
}

@end
#endif
