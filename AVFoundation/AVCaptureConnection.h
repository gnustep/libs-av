/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVCaptureConnection_h_GNUSTEP_INCLUDE
#define _AVCaptureConnection_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)
@class AVCaptureOutput;

@interface AVCaptureConnection : NSObject
{
  AVCaptureOutput *_output;
  NSArray *_inputPorts;
  BOOL _enabled;
}
@property (nonatomic, readonly) NSArray *inputPorts;
@property (nonatomic, assign) BOOL enabled;

+ (id) connectionWithInputPorts: (NSArray *)ports output: (AVCaptureOutput *)output;

- (id) initWithInputPorts: (NSArray *)ports output: (AVCaptureOutput *)output;

- (AVCaptureOutput *) output;

- (BOOL) isEnabled;

- (BOOL) isActive;

- (void) invalidate;
@end
#endif
#endif
