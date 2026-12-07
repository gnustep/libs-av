/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVAssetWriterInputGroup.h>
#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVAssetWriterInputGroup

+ (id) assetWriterInputGroupWithInputs: (NSArray *)inputs
                         defaultInput: (id)defaultInput
{
  return AUTORELEASE([[self alloc] initWithInputs: inputs
    defaultInput: defaultInput]);
}

- (id) initWithInputs: (NSArray *)inputs defaultInput: (id)defaultInput
{
  self = [super init];
  if (self != nil)
    {
      if (defaultInput != nil && ![inputs containsObject: defaultInput])
        {
          RELEASE(self);
          [NSException raise: NSInvalidArgumentException
                      format: @"Default input must belong to the group"];
          return nil;
        }
      ASSIGNCOPY(_inputs, inputs);
      ASSIGN(_defaultInput, defaultInput);
    }
  return self;
}

- (NSArray *) inputs
{
  return _inputs;
}

- (id) defaultInput
{
  return _defaultInput;
}

- (void) dealloc
{
  RELEASE(_inputs);
  RELEASE(_defaultInput);
  DEALLOC
}

@end

#endif
