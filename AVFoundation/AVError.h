/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVError_h_GNUSTEP_INCLUDE
#define _AVError_h_GNUSTEP_INCLUDE

#import <Foundation/NSError.h>

extern NSString * const AVFoundationErrorDomain;

typedef enum
{
  AVErrorUnknown = -11800,
  AVErrorOperationNotSupportedForAsset = -11838
} AVError;

#endif
