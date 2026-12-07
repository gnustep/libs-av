/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _GSAVMediaSettings_h_GNUSTEP_INCLUDE
#define _GSAVMediaSettings_h_GNUSTEP_INCLUDE

#import <Foundation/NSString.h>

/* Standard AVFoundation settings plus GNUstep-only portable format choices. */
extern NSString * const AVVideoCodecKey;
extern NSString * const AVVideoWidthKey;
extern NSString * const AVVideoHeightKey;
extern NSString * const AVVideoCompressionPropertiesKey;
extern NSString * const AVVideoAverageBitRateKey;
extern NSString * const AVVideoExpectedSourceFrameRateKey;
extern NSString * const AVVideoMaxKeyFrameIntervalKey;
extern NSString * const AVVideoCodecTypeH264;
extern NSString * const AVVideoCodecTypeHEVC;
extern NSString * const AVVideoCodecTypeJPEG;
extern NSString * const AVFormatIDKey;
extern NSString * const AVEncoderBitRateKey;
extern NSString * const AVLinearPCMBitDepthKey;
extern NSString * const AVLinearPCMIsFloatKey;
extern NSString * const AVFileTypeMPEG4;
extern NSString * const AVFileTypeQuickTimeMovie;
extern NSString * const AVFileTypeAppleM4A;
extern NSString * const AVFileTypeWAVE;
extern NSString * const GSAVFileTypeMatroska;
extern NSString * const GSAVVideoCodecMPEG4;
extern NSString * const GSAVVideoCodecFFV1;
extern NSString * const GSAVAudioCodecKey;
extern NSString * const GSAVPixelFormatKey;

extern NSString * const GSAVFileTypeMPEGTS;
extern NSString * const GSAVMetadataFormatKey;

BOOL GSAVMediaBackendAvailable(void);

#endif
