/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVAudioMix.h>
#import <AVFoundation/AVMutableAudioMix.h>
#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVAudioMix

- (id) init
{
  self = [super init];
  if (self != nil)
    {
      _inputParameters = [[NSArray alloc] init];
    }
  return self;
}

- (NSArray *) inputParameters
{
  return _inputParameters;
}

- (void) dealloc
{
  RELEASE(_inputParameters);
  DEALLOC
}

- (id) copyWithZone: (NSZone *)zone
{
  AVAudioMix *copy;

  copy = [[AVAudioMix allocWithZone: zone] init];
  ASSIGNCOPY(copy->_inputParameters, _inputParameters);
  return copy;
}

- (id) mutableCopyWithZone: (NSZone *)zone
{
  id copy;

  copy = [[NSClassFromString(@"AVMutableAudioMix") allocWithZone: zone] init];
  [copy setInputParameters: _inputParameters];
  return copy;
}

@end

#endif
