/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/GSAVMediaSettings.h>

NSString * const AVVideoCodecKey = @"AVVideoCodecKey";
NSString * const AVVideoWidthKey = @"AVVideoWidthKey";
NSString * const AVVideoHeightKey = @"AVVideoHeightKey";
NSString * const AVVideoCompressionPropertiesKey = @"AVVideoCompressionPropertiesKey";
NSString * const AVVideoAverageBitRateKey = @"AVVideoAverageBitRateKey";
NSString * const AVVideoExpectedSourceFrameRateKey = @"AVVideoExpectedSourceFrameRateKey";
NSString * const AVVideoMaxKeyFrameIntervalKey = @"AVVideoMaxKeyFrameIntervalKey";
NSString * const AVVideoCodecTypeH264 = @"avc1";
NSString * const AVVideoCodecTypeHEVC = @"hvc1";
NSString * const AVVideoCodecTypeJPEG = @"jpeg";
NSString * const AVFormatIDKey = @"AVFormatIDKey";
NSString * const AVEncoderBitRateKey = @"AVEncoderBitRateKey";
NSString * const AVLinearPCMBitDepthKey = @"AVLinearPCMBitDepthKey";
NSString * const AVLinearPCMIsFloatKey = @"AVLinearPCMIsFloatKey";
NSString * const AVFileTypeMPEG4 = @"public.mpeg-4";
NSString * const AVFileTypeQuickTimeMovie = @"com.apple.quicktime-movie";
NSString * const AVFileTypeAppleM4A = @"com.apple.m4a-audio";
NSString * const AVFileTypeWAVE = @"com.microsoft.waveform-audio";
NSString * const GSAVFileTypeMatroska = @"org.matroska.mkv";
NSString * const GSAVVideoCodecMPEG4 = @"mp4v";
NSString * const GSAVVideoCodecFFV1 = @"ffv1";
NSString * const GSAVAudioCodecKey = @"GSAVAudioCodec";
NSString * const GSAVPixelFormatKey = @"GSAVPixelFormat";

NSString * const GSAVFileTypeMPEGTS = @"org.gnustep.mpegts";
NSString * const GSAVMetadataFormatKey = @"GSAVMetadataFormat";

BOOL
GSAVMediaBackendAvailable(void)
{
#ifdef AVFOUNDATION_HAVE_FFMPEG_MEDIA
  return YES;
#else
  return NO;
#endif
}

