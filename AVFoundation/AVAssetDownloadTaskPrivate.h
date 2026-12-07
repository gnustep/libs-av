/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVAssetDownloadTaskPrivate_h_GNUSTEP_INCLUDE
#define _AVAssetDownloadTaskPrivate_h_GNUSTEP_INCLUDE

#import <AVFoundation/AVAssetDownloadTask.h>

#if GS_HAVE_NSURLSESSION
#if OS_API_VERSION(MAC_OS_X_VERSION_10_9, GS_API_LATEST)

/* Construction hook for AVAssetDownloadURLSession. Not installed publicly. */
@interface AVAssetDownloadTask (Private)

- (id) _initWithURLAsset: (AVURLAsset *)asset
         destinationURL: (NSURL *)destinationURL
                options: (NSDictionary *)options;
- (void) _setDownloadSession: (id)session;

@end

#endif
#endif

#endif
