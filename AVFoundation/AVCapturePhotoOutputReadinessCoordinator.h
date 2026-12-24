/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVCapturePhotoOutputReadinessCoordinator_h_GNUSTEP_INCLUDE
#define _AVCapturePhotoOutputReadinessCoordinator_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)
@class AVCapturePhotoOutput;

@interface AVCapturePhotoOutputReadinessCoordinator : NSObject
{
  AVCapturePhotoOutput *_photoOutput;
}
@property (nonatomic, readonly) AVCapturePhotoOutput *photoOutput;

- (id) initWithPhotoOutput: (AVCapturePhotoOutput *)output;

- (BOOL) isReadyForCapture;
@end
#endif
#endif
