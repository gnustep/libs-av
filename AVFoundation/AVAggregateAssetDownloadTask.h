/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVAggregateAssetDownloadTask_h_GNUSTEP_INCLUDE
#define _AVAggregateAssetDownloadTask_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>
#import <AVFoundation/AVAssetDownloadTask.h>

#if GS_HAVE_NSURLSESSION && OS_API_VERSION(MAC_OS_X_VERSION_10_9, GS_API_LATEST)

@interface AVAggregateAssetDownloadTask : AVAssetDownloadTask

- (NSArray *) mediaSelections;
@end
#endif
#endif
