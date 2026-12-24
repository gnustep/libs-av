/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVCaptureConnection.h>
#import <AVFoundation/AVCaptureInputPort.h>
#import <AVFoundation/AVCaptureOutput.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVCaptureConnection
@synthesize inputPorts = _inputPorts;
@synthesize enabled = _enabled;

+ (id) connectionWithInputPorts: (NSArray *)ports output: (AVCaptureOutput *)output
{
  return AUTORELEASE([[self alloc] initWithInputPorts: ports output: output]);
}

- (id) initWithInputPorts: (NSArray *)ports output: (AVCaptureOutput *)output
{
  if ((self = [super init]))
    {
      if (![ports count] || !output)
        {
          RELEASE(self);
          return nil;
        }
      ASSIGNCOPY(_inputPorts, ports);
      _output = output;
      _enabled = YES;
    }
  return self;
}

- (AVCaptureOutput *) output
{
  return _output;
}

- (BOOL) isEnabled
{
  return _enabled;
}

- (BOOL) isActive
{
  if (!_enabled || !_output)
    return NO;
  for (AVCaptureInputPort *port in _inputPorts)
    if ([port isEnabled])
      return YES;
  return NO;
}

- (void) invalidate
{
  _output = nil;
}

- (void) dealloc
{
  RELEASE(_inputPorts);
  DEALLOC
}

@end
#endif
