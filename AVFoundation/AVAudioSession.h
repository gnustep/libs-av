/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVAudioSession_h_GNUSTEP_INCLUDE
#define _AVAudioSession_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)
extern NSString *const AVAudioSessionCategoryAmbient;
extern NSString *const AVAudioSessionCategoryPlayback;
extern NSString *const AVAudioSessionCategoryRecord;
extern NSString *const AVAudioSessionCategoryPlayAndRecord;

@interface AVAudioSession : NSObject
{
  NSString *_category;
  BOOL _active;
  double _sampleRate;
}
@property (nonatomic, readonly) NSString *category;
@property (nonatomic, readonly) BOOL active;
@property (nonatomic, readonly) double sampleRate;

- (id) init;

+ (id) sharedInstance;

- (BOOL) setCategory: (NSString *)category error: (NSError **)error;

- (BOOL) setPreferredSampleRate: (double)rate error: (NSError **)error;

- (BOOL) setActive: (BOOL)active error: (NSError **)error;

- (NSArray *) availableInputs;

- (BOOL) isInputAvailable;
@end
#endif
#endif
