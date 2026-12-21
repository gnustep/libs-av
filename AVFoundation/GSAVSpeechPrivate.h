/* SPDX-License-Identifier: LGPL-2.0-or-later */
#import <AVFoundation/AVSpeechSynthesizer.h>

typedef struct
{
  NSUInteger frame;
  NSRange range;
} GSAVSpeechWord;

@interface GSAVSpeechJob : NSObject
{
@public
  AVSpeechUtterance *utterance;
  AVSpeechSynthesizerBufferCallback callback;
  NSMutableData *samples;
  NSMutableData *words;
  int sampleRate;
  AVSpeechSynthesizer *owner;
}
@end

@interface AVSpeechSynthesizer (SpeechWorker)
- (BOOL) _speechCancelled;
@end

BOOL GSAVRenderSpeech(GSAVSpeechJob *job);
