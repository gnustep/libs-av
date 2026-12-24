/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <Foundation/Foundation.h>

/* The owner invalidates the timer on its run loop before deallocation.
   Forward without retaining it for the entire lifetime of the timer. */
@interface GSAVRunLoopTimer : NSObject
{
  id _owner;
  SEL _action;
}
+ (NSTimer *) schedule: (NSTimeInterval)interval
                target: (id)owner selector: (SEL)action;
@end
