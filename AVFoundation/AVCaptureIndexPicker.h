/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVCaptureIndexPicker_h_GNUSTEP_INCLUDE
#define _AVCaptureIndexPicker_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>
#import <AVFoundation/AVCaptureControl.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVCaptureIndexPicker : AVCaptureControl
{
  NSString *_localizedTitle;
  NSString *_symbolName;
  NSArray *_localizedIndexTitles;
  NSInteger _selectedIndex;
}
@property (nonatomic, readonly) NSString *localizedTitle;
@property (nonatomic, readonly) NSString *symbolName;
@property (nonatomic, readonly) NSArray *localizedIndexTitles;
@property (nonatomic, readonly) NSInteger selectedIndex;

- (id) initWithLocalizedTitle: (NSString *)title
                  symbolName: (NSString *)symbol
        localizedIndexTitles: (NSArray *)titles;

- (void) setSelectedIndex: (NSInteger)index;

- (NSInteger) numberOfIndexes;
@end
#endif
#endif
