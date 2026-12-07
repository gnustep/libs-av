/* Copyright (C) 2026 Free Software Foundation, Inc.

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <Foundation/Foundation.h>
#import <AVFoundation/AVAssetDownloadConfiguration.h>
#import <AVFoundation/AVURLAsset.h>
#import <AVFoundation/AVMediaSelection.h>
#include <assert.h>

static BOOL assetWasDeallocated = NO;

@interface TestDownloadAsset : AVURLAsset

@end

@implementation TestDownloadAsset

- (void) dealloc
{
  assetWasDeallocated = YES;
  DEALLOC
}

@end

int
main(void)
{
  CREATE_AUTORELEASE_POOL(pool);
  AVAssetDownloadConfiguration *configuration;
  AVAssetDownloadConfiguration *other;
  AVAssetDownloadContentConfiguration *primary;
  AVAssetDownloadContentConfiguration *copied;
  AVURLAsset *asset;
  NSMutableString *title;
  NSMutableData *artwork;
  NSMutableArray *array;
  AVMediaSelection *selection;
  BOOL raised;

  {
    CREATE_AUTORELEASE_POOL(factoryPool);
    asset = [[TestDownloadAsset alloc] init];
    title = [NSMutableString stringWithString: @"Offline movie"];
    configuration = RETAIN([AVAssetDownloadConfiguration
      downloadConfigurationWithAsset: asset title: title]);
    [title appendString: @" changed"];
    RELEASE(asset);
    RELEASE(factoryPool);
  }
  assert(!assetWasDeallocated);
  assert([[configuration valueForKey: @"title"]
    isEqualToString: @"Offline movie"]);
  assert([configuration artworkData] == nil);
  assert([configuration optimizesAuxiliaryContentConfigurations]);
  assert(![configuration downloadsInterstitialAssets]);
  assert([[configuration auxiliaryContentConfigurations] count] > 0);
  primary = [configuration primaryContentConfiguration];
  assert(primary != nil);
  assert(primary == [configuration primaryContentConfiguration]);
  assert([primary variantQualifiers] != nil);
  assert([[primary variantQualifiers] count] == 0);
  assert([primary mediaSelections] != nil);
  assert([[primary mediaSelections] count] == 0);
  assert(primary != [[configuration auxiliaryContentConfigurations]
    objectAtIndex: 0]);

  artwork = [NSMutableData dataWithBytes: "image" length: 5];
  [configuration setArtworkData: artwork];
  [artwork setLength: 0];
  assert([[configuration artworkData] length] == 5);
  [configuration setArtworkData: [configuration artworkData]];
  assert([[configuration artworkData] length] == 5);
  [configuration setArtworkData: nil];
  assert([configuration artworkData] == nil);

  selection = AUTORELEASE([[AVMediaSelection alloc] init]);
  array = [NSMutableArray arrayWithObject: selection];
  [primary setMediaSelections: array];
  [array removeAllObjects];
  assert([[primary mediaSelections] count] == 1);
  assert([[primary mediaSelections] objectAtIndex: 0] == selection);
  /* Qualifiers are stored opaquely; variant evaluation belongs to a task. */
  [array addObject: @"qualifier"];
  [primary setVariantQualifiers: array];
  [array removeAllObjects];
  assert([[primary variantQualifiers] count] == 1);
  copied = [primary copy];
  assert(copied != primary);
  [primary setMediaSelections: [NSArray array]];
  [primary setVariantQualifiers: [NSArray array]];
  assert([[copied mediaSelections] count] == 1);
  assert([[copied variantQualifiers] count] == 1);

  [array addObject: copied];
  [configuration setAuxiliaryContentConfigurations: array];
  [array removeAllObjects];
  assert([[configuration auxiliaryContentConfigurations] count] == 1);
  assert([[configuration auxiliaryContentConfigurations] objectAtIndex: 0]
    == copied);
  RELEASE(copied);
  [configuration setAuxiliaryContentConfigurations: [NSArray array]];
  assert([[configuration auxiliaryContentConfigurations] count] == 0);
  [configuration setOptimizesAuxiliaryContentConfigurations: NO];
  [configuration setDownloadsInterstitialAssets: YES];
  assert(![configuration optimizesAuxiliaryContentConfigurations]);
  assert([configuration downloadsInterstitialAssets]);

  /* There is no public criteria getter; inspect the stored snapshot by KVC. */
  [array addObject: @"criteria"];
  [configuration setInterstitialMediaSelectionCriteria: array
                               forMediaCharacteristic: @"audible"];
  [array removeAllObjects];
  assert([[[configuration valueForKey: @"interstitialMediaSelectionCriteria"]
    objectForKey: @"audible"] count] == 1);
  [configuration setInterstitialMediaSelectionCriteria: [NSArray array]
                               forMediaCharacteristic: @"audible"];
  assert([[[configuration valueForKey: @"interstitialMediaSelectionCriteria"]
    objectForKey: @"audible"] count] == 0);

  other = [AVAssetDownloadConfiguration downloadConfigurationWithAsset:
    [configuration valueForKey: @"asset"] title: @"Other"];
  assert([other primaryContentConfiguration] != primary);
  assert([other optimizesAuxiliaryContentConfigurations]);
  assert(![other downloadsInterstitialAssets]);

  raised = NO;
  @try
    {
      [AVAssetDownloadConfiguration downloadConfigurationWithAsset: nil
                                                           title: @"Invalid"];
    }
  @catch (NSException *exception)
    {
      raised = [[exception name] isEqual: NSInvalidArgumentException];
    }
  assert(raised);
  raised = NO;
  @try
    {
      [AVAssetDownloadConfiguration downloadConfigurationWithAsset:
        [configuration valueForKey: @"asset"] title: nil];
    }
  @catch (NSException *exception)
    {
      raised = [[exception name] isEqual: NSInvalidArgumentException];
    }
  assert(raised);

  RELEASE(configuration);
  RELEASE(pool);
  assert(assetWasDeallocated);
  return 0;
}

