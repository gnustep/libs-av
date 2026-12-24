/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import "GSAVRunLoopTimer.h"

@implementation GSAVRunLoopTimer

+ (NSTimer *) schedule: (NSTimeInterval)interval
                target: (id)owner selector: (SEL)action
{
  GSAVRunLoopTimer *proxy = AUTORELEASE([self new]);
  proxy->_owner = owner;
  proxy->_action = action;
  return [NSTimer scheduledTimerWithTimeInterval: interval target: proxy
    selector: @selector(_fire:) userInfo: nil repeats: YES];
}

- (void) _fire: (NSTimer *)timer
{
  id owner = RETAIN(_owner);
  [owner performSelector: _action withObject: timer];
  RELEASE(owner);
}
@end
