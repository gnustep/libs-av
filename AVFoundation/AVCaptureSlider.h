/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVCaptureSlider_h_GNUSTEP_INCLUDE
#define _AVCaptureSlider_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>
#import <AVFoundation/AVCaptureControl.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVCaptureSlider : AVCaptureControl
{
  NSString *_localizedTitle;
  NSString *_symbolName;
  float _minValue;
  float _maxValue;
  float _step;
  float _value;
}
@property (nonatomic, readonly) NSString *localizedTitle;
@property (nonatomic, readonly) NSString *symbolName;
@property (nonatomic, readonly) float minValue;
@property (nonatomic, readonly) float maxValue;
@property (nonatomic, readonly) float step;
@property (nonatomic, readonly) float value;

- (id) initWithLocalizedTitle: (NSString *)title
                  symbolName: (NSString *)symbol
                    minValue: (float)minimum
                    maxValue: (float)maximum;

- (id) initWithLocalizedTitle: (NSString *)title
                  symbolName: (NSString *)symbol
                    minValue: (float)minimum
                    maxValue: (float)maximum
                        step: (float)step;

- (void) setValue: (float)value;
@end
#endif
#endif
