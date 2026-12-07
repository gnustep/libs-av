/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _GSAVAssetIOPrivate_h_GNUSTEP_INCLUDE
#define _GSAVAssetIOPrivate_h_GNUSTEP_INCLUDE

#import <AVFoundation/AVAssetReader.h>
#import <AVFoundation/AVAssetReaderTrackOutput.h>
#import <AVFoundation/AVAssetWriter.h>
#import "GSAVMediaBackendPrivate.h"

@interface AVAssetReader (Backend)

- (GSAVSampleBuffer *) _copySampleForOutput: (AVAssetReaderOutput *)output;

@end

@interface AVAssetReaderOutput (Backend)

- (AVAssetReader *) _reader;
- (void) _setReader: (AVAssetReader *)reader;
- (GSAVDecoder *) _decoder;
- (void) _setDecoder: (GSAVDecoder *)decoder;

@end

@interface AVAssetWriterInput (Backend)

- (AVAssetWriter *) _writer;
- (void) _setWriter: (AVAssetWriter *)writer;
- (BOOL) _finished;
- (BOOL) _failWithError: (NSError *)error;

@end

@interface AVAssetWriter (Backend)

- (BOOL) _appendSample: (GSAVSampleBuffer *)sample
                input: (AVAssetWriterInput *)input;
- (BOOL) _isReadyForInput: (AVAssetWriterInput *)input;
- (BOOL) _failWithError: (NSError *)error;

@end

#endif
