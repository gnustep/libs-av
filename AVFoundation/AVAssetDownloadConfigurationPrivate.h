/* Copyright (C) 2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVAssetDownloadConfigurationPrivate_h_GNUSTEP_INCLUDE
#define _AVAssetDownloadConfigurationPrivate_h_GNUSTEP_INCLUDE

#import <AVFoundation/AVAssetDownloadConfiguration.h>

@interface AVAssetDownloadConfiguration (Private)

/**
 * Returns the asset retained by the download configuration.
 */
- (AVURLAsset *) _downloadAsset;

/**
 * Returns the copied download title.
 */
- (NSString *) _downloadTitle;

@end

#endif
