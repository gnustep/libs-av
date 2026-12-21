/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVSpeechSynthesizer_h_GNUSTEP_INCLUDE
#define _AVSpeechSynthesizer_h_GNUSTEP_INCLUDE

#import <Foundation/NSObject.h>
#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

#import <AVFoundation/AVSpeechUtterance.h>
#import <AVFoundation/AVSpeechSynthesisVoice.h>
#import <AVFoundation/AVAudioPCMBuffer.h>
#import <GNUstepBase/GSBlocks.h>

@class AVSpeechSynthesizer;
typedef NS_ENUM(NSInteger, AVSpeechBoundary)
{
  AVSpeechBoundaryImmediate,
  AVSpeechBoundaryWord
};

DEFINE_BLOCK_TYPE(AVSpeechSynthesizerBufferCallback, void, AVAudioPCMBuffer *);

@protocol AVSpeechSynthesizerDelegate <NSObject>
@optional
- (void) speechSynthesizer: (AVSpeechSynthesizer *)sender
         didStartSpeechUtterance: (AVSpeechUtterance *)utterance;
- (void) speechSynthesizer: (AVSpeechSynthesizer *)sender
         didFinishSpeechUtterance: (AVSpeechUtterance *)utterance;
- (void) speechSynthesizer: (AVSpeechSynthesizer *)sender
         didPauseSpeechUtterance: (AVSpeechUtterance *)utterance;
- (void) speechSynthesizer: (AVSpeechSynthesizer *)sender
         didContinueSpeechUtterance: (AVSpeechUtterance *)utterance;
- (void) speechSynthesizer: (AVSpeechSynthesizer *)sender
         didCancelSpeechUtterance: (AVSpeechUtterance *)utterance;
- (void) speechSynthesizer: (AVSpeechSynthesizer *)sender
         willSpeakRangeOfSpeechString: (NSRange)range
         utterance: (AVSpeechUtterance *)utterance;
@end

@interface AVSpeechSynthesizer : NSObject
{
  NSMutableArray *_queue;
  id<AVSpeechSynthesizerDelegate> _delegate;
  NSError *_error;
  BOOL _paused;
  BOOL _pauseAtWord;
  BOOL _stopAtWord;
  BOOL _cancelled;
}

/** The delegate is unretained. Notifications run on the main thread. */
- (id<AVSpeechSynthesizerDelegate>) delegate;
- (void) setDelegate: (id<AVSpeechSynthesizerDelegate>)delegate;
/** Enqueues speech for asynchronous playback. Keep the utterance unchanged
 * until it finishes or is cancelled. */
- (void) speakUtterance: (AVSpeechUtterance *)utterance;
/** Delivers mono float PCM on a worker thread, ending with a zero-length
 * buffer on successful completion. Does not open an audio device. */
- (void) writeUtterance: (AVSpeechUtterance *)utterance
       toBufferCallback: (AVSpeechSynthesizerBufferCallback)callback;
- (BOOL) isSpeaking;
- (BOOL) isPaused;
- (BOOL) pauseSpeakingAtBoundary: (AVSpeechBoundary)boundary;
- (BOOL) continueSpeaking;
- (BOOL) stopSpeakingAtBoundary: (AVSpeechBoundary)boundary;
/** GNUstep extension. The most recent synthesis or playback failure. */
- (NSError *) error;
@end

#endif
#endif
