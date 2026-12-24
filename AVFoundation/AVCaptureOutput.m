/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVCaptureOutput.h>
#import <Foundation/Foundation.h>
#import "AVCaptureConnection.h"
#import "AVCaptureInputPort.h"

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVCaptureOutput

- (id) init
{
  self = [super init];
  if (self != nil)
    {
      _connections = [[NSArray alloc] init];
    }
  return self;
}

- (NSArray *) connections
{
  return _connections;
}

- (void) dealloc
{
  for (AVCaptureConnection *connection in _connections)
    [connection invalidate];
  RELEASE(_connections);
  DEALLOC
}

- (id) connectionWithMediaType: (NSString *)mediaType
{
  for (AVCaptureConnection *connection in _connections)
    for (AVCaptureInputPort *port in [connection inputPorts])
      if ([[port mediaType] isEqual: mediaType]) return connection;
  return nil;
}

- (void) _setCapturePorts: (NSArray *)ports
{
  for (AVCaptureConnection *connection in _connections)
    [connection invalidate];
  AVCaptureConnection *connection = [AVCaptureConnection
    connectionWithInputPorts: ports output: self];
  ASSIGN(_connections, connection ? [NSArray arrayWithObject: connection]
    : [NSArray array]);
}

@end

#endif
