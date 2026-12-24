/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVAggregateAssetDownloadTask.h>

#if GS_HAVE_NSURLSESSION && OS_API_VERSION(MAC_OS_X_VERSION_10_9, GS_API_LATEST)

@implementation AVAggregateAssetDownloadTask

- (NSArray *) mediaSelections
{
  return [[self options] objectForKey: @"GNUstepMediaSelections"]
           ?: [NSArray array];
}

@end
#endif
