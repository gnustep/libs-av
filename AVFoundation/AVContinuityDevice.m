/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVContinuityDevice.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVContinuityDevice
@synthesize uniqueID = _uniqueID;
@synthesize localizedName = _localizedName;
@synthesize videoDevices = _videoDevices;
@synthesize audioDevices = _audioDevices;

- (id) initWithUniqueID: (NSString *)identifier
                  name: (NSString *)name
          videoDevices: (NSArray *)video
          audioDevices: (NSArray *)audio
{
  if ((self = [super init]))
    {
      if (![identifier length])
        {
          RELEASE(self);
          return nil;
        }
      ASSIGNCOPY(_uniqueID, identifier);
      ASSIGNCOPY(_localizedName, name);
      ASSIGNCOPY(_videoDevices, video);
      ASSIGNCOPY(_audioDevices, audio);
    }
  return self;
}

- (BOOL) isConnected
{
  return [_videoDevices count] + [_audioDevices count] > 0;
}

- (void) disconnect
{
  DESTROY(_videoDevices);
  DESTROY(_audioDevices);
}

- (void) dealloc
{
  RELEASE(_uniqueID);
  RELEASE(_localizedName);
  RELEASE(_videoDevices);
  RELEASE(_audioDevices);
  DEALLOC
}

@end
#endif
