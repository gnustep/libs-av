/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVSpeechSynthesisProviderAudioUnit.h>
#import <AVFoundation/AVSpeechSynthesisVoice.h>
#import <AVFoundation/AVSpeechSynthesizer.h>
#import <AVFoundation/AVSpeechUtterance.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVSpeechSynthesisProviderAudioUnit
@synthesize synthesizer = _synthesizer;

- (id) init
{
  if ((self = [super init]))
    {
      _synthesizer = [AVSpeechSynthesizer new];
    }
  return self;
}

- (NSArray *) speechVoices
{
  return [AVSpeechSynthesisVoice speechVoices];
}

- (void) synthesizeUtterance: (AVSpeechUtterance *)utterance
           toBufferCallback: (AVSpeechSynthesizerBufferCallback)callback
{
  [_synthesizer writeUtterance: utterance toBufferCallback: callback];
}

- (void) cancelSpeechRequest
{
  [_synthesizer stopSpeakingAtBoundary: AVSpeechBoundaryImmediate];
}

- (void) dealloc
{
  RELEASE(_synthesizer);
  DEALLOC
}

@end
#endif
