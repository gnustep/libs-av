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

/**
 * Returns the next retained sample for <var>output</var>, updating reader
 * status on failure or completion. Returns nil when no sample is available.
 * The caller must release a returned sample.
 */
- (GSAVSampleBuffer *) _copySampleForOutput: (AVAssetReaderOutput *)output;

@end

@interface AVAssetReaderOutput (Backend)

/**
 * Returns the nonretained reader associated with this output.
 */
- (AVAssetReader *) _reader;

/**
 * Associates <var>reader</var> with this output without retaining it.
 */
- (void) _setReader: (AVAssetReader *)reader;

/**
 * Returns the decoder used by this output.
 */
- (GSAVDecoder *) _decoder;

/**
 * Retains <var>decoder</var> as this output's decoder, releasing the
 * previous decoder.
 */
- (void) _setDecoder: (GSAVDecoder *)decoder;

@end

@interface AVAssetWriterInput (Backend)

/**
 * Returns the nonretained writer associated with this input.
 */
- (AVAssetWriter *) _writer;

/**
 * Associates <var>writer</var> with this input without retaining it.
 */
- (void) _setWriter: (AVAssetWriter *)writer;

/**
 * Returns YES if this input has been marked as finished.
 */
- (BOOL) _finished;

/**
 * Records <var>error</var> as a writer failure and returns NO.
 */
- (BOOL) _failWithError: (NSError *)error;

@end

@interface AVAssetWriter (Backend)

/**
 * Appends <var>sample</var> for <var>input</var>, returning YES on success.
 * Returns NO for backpressure, inactive writing, or failure; errors update
 * writer status.
 */
- (BOOL) _appendSample: (GSAVSampleBuffer *)sample
                input: (AVAssetWriterInput *)input;

/**
 * Returns YES if an active writing session can accept data for
 * <var>input</var>.
 */
- (BOOL) _isReadyForInput: (AVAssetWriterInput *)input;

/**
 * Records <var>error</var> as a writer failure and returns NO.
 */
- (BOOL) _failWithError: (NSError *)error;

@end

#endif
