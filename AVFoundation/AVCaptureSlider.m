/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVCaptureSlider.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVCaptureSlider
@synthesize localizedTitle = _localizedTitle;
@synthesize symbolName = _symbolName;
@synthesize minValue = _minValue;
@synthesize maxValue = _maxValue;
@synthesize step = _step;
@synthesize value = _value;

- (id) initWithLocalizedTitle: (NSString *)title
                  symbolName: (NSString *)symbol
                    minValue: (float)minimum
                    maxValue: (float)maximum
{
  return [self initWithLocalizedTitle: title
                           symbolName: symbol
                             minValue: minimum
                             maxValue: maximum
                                 step: 0];
}

- (id) initWithLocalizedTitle: (NSString *)title
                  symbolName: (NSString *)symbol
                    minValue: (float)minimum
                    maxValue: (float)maximum
                        step: (float)step
{
  if ((self = [super init]))
    {
      if (!(maximum >= minimum && step >= 0))
        {
          RELEASE(self);
          return nil;
        }
      ASSIGNCOPY(_localizedTitle, title);
      ASSIGNCOPY(_symbolName, symbol);
      _value = _minValue = minimum;
      _maxValue = maximum;
      _step = step;
    }
  return self;
}

- (void) setValue: (float)value
{
  if (!isfinite(value))
    return;
  if (_step > 0)
    value = _minValue + roundf((value - _minValue) / _step) * _step;
  _value = MIN(_maxValue, MAX(_minValue, value));
}

- (void) dealloc
{
  RELEASE(_localizedTitle);
  RELEASE(_symbolName);
  DEALLOC
}

@end
#endif
