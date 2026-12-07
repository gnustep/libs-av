/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVAssetDownloadConfiguration.h>
#import "AVAssetDownloadConfigurationPrivate.h"
#import <AVFoundation/AVURLAsset.h>
#import <Foundation/NSData.h>
#import <Foundation/NSDictionary.h>
#import <Foundation/NSException.h>
#import <Foundation/NSString.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVAssetDownloadConfiguration

- (AVURLAsset *) _downloadAsset
{
  return _asset;
}

- (NSString *) _downloadTitle
{
  return _title;
}

+ (id) downloadConfigurationWithAsset: (AVURLAsset *)asset
                               title: (NSString *)title
{
  AVAssetDownloadConfiguration *configuration;

  if (asset == nil || title == nil)
    {
      [NSException raise: NSInvalidArgumentException
                  format: @"A download configuration needs an asset and title"];
    }
  configuration = AUTORELEASE([[self alloc] init]);
  ASSIGN(configuration->_asset, asset);
  ASSIGNCOPY(configuration->_title, title);
  return configuration;
}

- (id) init
{
  self = [super init];
  if (self != nil)
    {
      AVAssetDownloadContentConfiguration *auxiliary;

      _primaryContentConfiguration =
        [[AVAssetDownloadContentConfiguration alloc] init];
      /* Use automatic selection for the default auxiliary content until
       * variant selection is available in the download implementation.
       */
      auxiliary = [[AVAssetDownloadContentConfiguration alloc] init];
      _auxiliaryContentConfigurations =
        [[NSArray alloc] initWithObjects: auxiliary, nil];
      RELEASE(auxiliary);
      _interstitialMediaSelectionCriteria = [[NSMutableDictionary alloc] init];
      _optimizesAuxiliaryContentConfigurations = YES;
      _downloadsInterstitialAssets = NO;
    }
  return self;
}

- (void) dealloc
{
  RELEASE(_asset);
  RELEASE(_title);
  RELEASE(_artworkData);
  RELEASE(_primaryContentConfiguration);
  RELEASE(_auxiliaryContentConfigurations);
  RELEASE(_interstitialMediaSelectionCriteria);
  DEALLOC
}

- (AVAssetDownloadContentConfiguration *) primaryContentConfiguration
{
  return _primaryContentConfiguration;
}

- (NSData *) artworkData
{
  return _artworkData;
}

- (void) setArtworkData: (NSData *)data
{
  ASSIGNCOPY(_artworkData, data);
}

- (NSArray *) auxiliaryContentConfigurations
{
  return _auxiliaryContentConfigurations;
}

- (void) setAuxiliaryContentConfigurations: (NSArray *)configurations
{
  ASSIGNCOPY(_auxiliaryContentConfigurations, configurations);
}

- (BOOL) optimizesAuxiliaryContentConfigurations
{
  return _optimizesAuxiliaryContentConfigurations;
}

- (void) setOptimizesAuxiliaryContentConfigurations: (BOOL)optimizes
{
  _optimizesAuxiliaryContentConfigurations = optimizes;
}

- (BOOL) downloadsInterstitialAssets
{
  return _downloadsInterstitialAssets;
}

- (void) setDownloadsInterstitialAssets: (BOOL)downloads
{
  _downloadsInterstitialAssets = downloads;
}

- (void) setInterstitialMediaSelectionCriteria: (NSArray *)criteria
                      forMediaCharacteristic: (NSString *)mediaCharacteristic
{
  NSArray *snapshot;

  if (criteria == nil || mediaCharacteristic == nil)
    {
      [NSException raise: NSInvalidArgumentException
                  format: @"Criteria and media characteristic are required"];
    }
  snapshot = [criteria copy];
  [_interstitialMediaSelectionCriteria setObject: snapshot
                                         forKey: mediaCharacteristic];
  RELEASE(snapshot);
}

@end

#endif
