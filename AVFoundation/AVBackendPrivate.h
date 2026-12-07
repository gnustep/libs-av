/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVBackendPrivate_h_GNUSTEP_INCLUDE
#define _AVBackendPrivate_h_GNUSTEP_INCLUDE

#import <AVFoundation/AVError.h>
#import <Foundation/NSDictionary.h>
#import <Foundation/NSException.h>
#import <Foundation/NSString.h>

static inline NSError *
AVUnsupportedBackendError(NSString *operation)
{
  NSString *message;

  message = [NSString stringWithFormat:
    @"%@ requires a backend not implemented by GNUstep AVFoundation",
    operation];
  return [NSError errorWithDomain: AVFoundationErrorDomain
    code: AVErrorOperationNotSupportedForAsset userInfo:
    [NSDictionary dictionaryWithObject: message
      forKey: NSLocalizedDescriptionKey]];
}

static inline void
AVRaiseUnsupportedBackend(NSString *operation)
{
  [NSException raise: NSInternalInconsistencyException
              format: @"%@", [AVUnsupportedBackendError(operation)
                localizedDescription]];
}

#endif
