/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVCaptureIndexPicker.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVCaptureIndexPicker
@synthesize localizedTitle = _localizedTitle;
@synthesize symbolName = _symbolName;
@synthesize localizedIndexTitles = _localizedIndexTitles;
@synthesize selectedIndex = _selectedIndex;

- (id) initWithLocalizedTitle: (NSString *)title
                  symbolName: (NSString *)symbol
        localizedIndexTitles: (NSArray *)titles
{
  if ((self = [super init]))
    {
      if (![titles count])
        {
          RELEASE(self);
          return nil;
        }
      ASSIGNCOPY(_localizedTitle, title);
      ASSIGNCOPY(_symbolName, symbol);
      ASSIGNCOPY(_localizedIndexTitles, titles);
    }
  return self;
}

- (void) setSelectedIndex: (NSInteger)index
{
  if (index >= 0 && index < [_localizedIndexTitles count])
    _selectedIndex = index;
}

- (NSInteger) numberOfIndexes
{
  return [_localizedIndexTitles count];
}

- (void) dealloc
{
  RELEASE(_localizedTitle);
  RELEASE(_symbolName);
  RELEASE(_localizedIndexTitles);
  DEALLOC
}

@end
#endif
