/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVCaptureAudioFileOutput_h_GNUSTEP_INCLUDE
#define _AVCaptureAudioFileOutput_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>
#import <AVFoundation/AVCaptureFileOutput.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)
@class GSAVSampleBuffer;

@interface AVCaptureAudioFileOutput : AVCaptureFileOutput

- (NSString *) mediaType;

- (NSString *) fileType;

- (NSDictionary *) settingsForSample: (GSAVSampleBuffer *)sample;
@end
#endif
#endif
