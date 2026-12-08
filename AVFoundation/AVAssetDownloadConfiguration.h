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

/**
 * Returns the artwork data associated with the download configuration.
 */
- (NSData *) artworkData;

/**
 * Sets the download artwork data to <var>data</var>.
 */
- (void) setArtworkData: (NSData *)data;

/**
 * Returns the primary content configuration for the download.
 */
- (AVAssetDownloadContentConfiguration *) primaryContentConfiguration;

/**
 * Returns the auxiliary content configurations for the download.
 */
- (NSArray *) auxiliaryContentConfigurations;

/**
 * Sets the auxiliary content configurations to <var>configurations</var>.
 */
- (void) setAuxiliaryContentConfigurations: (NSArray *)configurations;

/**
 * Returns YES if auxiliary content optimization is requested.
 */
- (BOOL) optimizesAuxiliaryContentConfigurations;

/**
 * Sets the auxiliary content optimization preference to
 * <var>optimizes</var>.
 */
- (void) setOptimizesAuxiliaryContentConfigurations: (BOOL)optimizes;

/**
 * Returns YES if downloading interstitial assets is requested.
 */
- (BOOL) downloadsInterstitialAssets;

/**
 * Sets the interstitial asset download preference to <var>downloads</var>.
 */
- (void) setDownloadsInterstitialAssets: (BOOL)downloads;

/**
 * Copies <var>criteria</var> for <var>mediaCharacteristic</var>; nil
 * criteria removes the entry. A nil media characteristic raises
 * NSInvalidArgumentException.
 */
- (void) setInterstitialMediaSelectionCriteria: (NSArray *)criteria
                      forMediaCharacteristic: (NSString *)mediaCharacteristic;

@end

#endif

#endif
