/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVAssetDownloadConfiguration_h_GNUSTEP_INCLUDE
#define _AVAssetDownloadConfiguration_h_GNUSTEP_INCLUDE

#import <Foundation/NSObject.h>
#import <AVFoundation/AVAssetDownloadContentConfiguration.h>

@class AVURLAsset;
@class NSData;
@class NSString;
@class NSMutableDictionary;

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVAssetDownloadConfiguration : NSObject
{
@private
  AVURLAsset *_asset;
  NSString *_title;
  NSData *_artworkData;
  AVAssetDownloadContentConfiguration *_primaryContentConfiguration;
  NSArray *_auxiliaryContentConfigurations;
  NSMutableDictionary *_interstitialMediaSelectionCriteria;
  BOOL _optimizesAuxiliaryContentConfigurations;
  BOOL _downloadsInterstitialAssets;
}

/** Creates a configuration retaining the asset and copying its title. */
+ (id) downloadConfigurationWithAsset: (AVURLAsset *)asset
                               title: (NSString *)title;

- (NSData *) artworkData;
- (void) setArtworkData: (NSData *)data;
- (AVAssetDownloadContentConfiguration *) primaryContentConfiguration;
- (NSArray *) auxiliaryContentConfigurations;
- (void) setAuxiliaryContentConfigurations: (NSArray *)configurations;
- (BOOL) optimizesAuxiliaryContentConfigurations;
- (void) setOptimizesAuxiliaryContentConfigurations: (BOOL)optimizes;
- (BOOL) downloadsInterstitialAssets;
- (void) setDownloadsInterstitialAssets: (BOOL)downloads;
- (void) setInterstitialMediaSelectionCriteria: (NSArray *)criteria
                      forMediaCharacteristic: (NSString *)mediaCharacteristic;

@end

#endif

#endif
