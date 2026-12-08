/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVAssetWriterInputGroup_h_GNUSTEP_INCLUDE
#define _AVAssetWriterInputGroup_h_GNUSTEP_INCLUDE

#import <Foundation/NSObject.h>
#import <Foundation/NSArray.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVAssetWriterInputGroup : NSObject
{
  NSArray * _inputs;
  id _defaultInput;
}

/**
 * Returns an autoreleased input group initialized with <var>inputs</var>
 * and <var>defaultInput</var>. A non-nil default must belong to the inputs.
 */
+ (id) assetWriterInputGroupWithInputs: (NSArray *)inputs
                         defaultInput: (id)defaultInput;

/**
 * Initializes a group by copying <var>inputs</var> and retaining
 * <var>defaultInput</var>. Raises NSInvalidArgumentException if a non-nil
 * default is not in the group.
 */
- (id) initWithInputs: (NSArray *)inputs defaultInput: (id)defaultInput;

/**
 * Returns the inputs associated with the receiver.
 */
- (NSArray *) inputs;

/**
 * Returns the default writer input, or nil if none was specified.
 */
- (id) defaultInput;

@end

#endif

#endif
