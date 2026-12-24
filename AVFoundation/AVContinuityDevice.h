/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVContinuityDevice_h_GNUSTEP_INCLUDE
#define _AVContinuityDevice_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVContinuityDevice : NSObject
{
  NSString *_uniqueID;
  NSString *_localizedName;
  NSArray *_videoDevices;
  NSArray *_audioDevices;
}
@property (nonatomic, readonly) NSString *uniqueID;
@property (nonatomic, readonly) NSString *localizedName;
@property (nonatomic, readonly) NSArray *videoDevices;
@property (nonatomic, readonly) NSArray *audioDevices;

- (id) initWithUniqueID: (NSString *)identifier
                  name: (NSString *)name
          videoDevices: (NSArray *)video
          audioDevices: (NSArray *)audio;

- (BOOL) isConnected;

- (void) disconnect;
@end
#endif
#endif
