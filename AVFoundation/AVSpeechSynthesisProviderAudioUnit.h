/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVSpeechSynthesisProviderAudioUnit_h_GNUSTEP_INCLUDE
#define _AVSpeechSynthesisProviderAudioUnit_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>
#import <AVFoundation/AVSpeechSynthesizer.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)
@class AVSpeechSynthesizer;
@class AVSpeechUtterance;

@interface AVSpeechSynthesisProviderAudioUnit : NSObject
{
  AVSpeechSynthesizer *_synthesizer;
}
@property (nonatomic, readonly) AVSpeechSynthesizer *synthesizer;

- (id) init;

- (NSArray *) speechVoices;

- (void) synthesizeUtterance: (AVSpeechUtterance *)utterance
           toBufferCallback: (AVSpeechSynthesizerBufferCallback)callback;

- (void) cancelSpeechRequest;
@end
#endif
#endif
