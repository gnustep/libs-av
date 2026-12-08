/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVAudioFile_h_GNUSTEP_INCLUDE
#define _AVAudioFile_h_GNUSTEP_INCLUDE

#import <Foundation/NSObject.h>
#import <Foundation/NSURL.h>
#import <Foundation/NSDictionary.h>
#import <Foundation/NSError.h>
#import <Foundation/NSFileHandle.h>
#import <AVFoundation/AVAudioPCMBuffer.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVAudioFile : NSObject
{
  NSURL *_url;
  NSFileHandle *_fileHandle;
  AVAudioFormat *_processingFormat;
  AVAudioFramePosition _length;
  BOOL _writing;
}

/**
 * Opens <var>url</var> for writing a 32-bit float WAVE file using
 * <var>settings</var>. Returns nil on failure and supplies an error through
 * <var>outError</var> when non-NULL.
 */
- (id) initForWriting: (NSURL *)url
             settings: (NSDictionary *)settings
                error: (NSError **)outError;

/**
 * Opens <var>url</var> for reading a simple 32-bit float RIFF/WAVE file.
 * Returns nil for unsupported or invalid data and supplies an error through
 * <var>outError</var> when non-NULL.
 */
- (id) initForReading: (NSURL *)url
                error: (NSError **)outError;

/**
 * Writes the valid frames in <var>buffer</var> to the file. Returns YES on
 * success or NO if the file is not open for writing, supplying
 * <var>outError</var> when non-NULL. The buffer format must match the
 * file's processing format.
 */
- (BOOL) writeFromBuffer: (AVAudioPCMBuffer *)buffer
                   error: (NSError **)outError;

/**
 * Reads frames at the current file position into <var>buffer</var> and
 * updates its frame length. The buffer format must match the file's
 * processing format. Returns NO and supplies <var>outError</var> when non-
 * NULL if the requested frames cannot be read.
 */
- (BOOL) readIntoBuffer: (AVAudioPCMBuffer *)buffer
                  error: (NSError **)outError;

/**
 * Returns the floating-point PCM format used by audio buffers for this
 * file.
 */
- (AVAudioFormat *) processingFormat;

/**
 * Returns the audio file length in sample frames.
 */
- (AVAudioFramePosition) length;

@end

#endif

#endif
