/* SPDX-License-Identifier: LGPL-2.0-or-later */
#import <AVFoundation/AVFoundation.h>
#include <assert.h>
#include <math.h>

@interface Observer : NSObject <AVSpeechSynthesizerDelegate>
{
@public
  NSUInteger started, finished, cancelled, words, paused, resumed;
}
@end
@implementation Observer
- (void) speechSynthesizer: (AVSpeechSynthesizer *)s didStartSpeechUtterance: (AVSpeechUtterance *)u
{ started++; }
- (void) speechSynthesizer: (AVSpeechSynthesizer *)s didFinishSpeechUtterance: (AVSpeechUtterance *)u
{ finished++; }
- (void) speechSynthesizer: (AVSpeechSynthesizer *)s didCancelSpeechUtterance: (AVSpeechUtterance *)u
{ cancelled++; }
- (void) speechSynthesizer: (AVSpeechSynthesizer *)s didPauseSpeechUtterance: (AVSpeechUtterance *)u
{ paused++; }
- (void) speechSynthesizer: (AVSpeechSynthesizer *)s didContinueSpeechUtterance: (AVSpeechUtterance *)u
{ resumed++; }
- (void) speechSynthesizer: (AVSpeechSynthesizer *)s
  willSpeakRangeOfSpeechString: (NSRange)range utterance: (AVSpeechUtterance *)u
{
  assert(NSMaxRange(range) <= [[u speechString] length]);
  words++;
}
@end

#define WAIT(condition) do { \
  NSDate *limit = [NSDate dateWithTimeIntervalSinceNow: 8]; \
  while (!(condition) && [limit timeIntervalSinceNow] > 0) \
    [[NSRunLoop currentRunLoop] runUntilDate: [NSDate dateWithTimeIntervalSinceNow: 0.01]]; \
  assert(condition); \
} while (0)

int main(int argc, char **argv)
{
  CREATE_AUTORELEASE_POOL(pool);
  AVSpeechSynthesizer *s = [AVSpeechSynthesizer new];
  Observer *observer = [Observer new];
  AVSpeechSynthesisVoice *voice = [AVSpeechSynthesisVoice voiceWithLanguage: @"en-US"];
  AVSpeechUtterance *u = [AVSpeechUtterance speechUtteranceWithString:
    @"One two three four five six seven."];
  __block NSUInteger frames = 0, end = 0;
  __block float peak = 0;
  AVSpeechSynthesizerBufferCallback collect = ^(AVAudioPCMBuffer *b) {
    NSUInteger i;
    if (![b frameLength]) end++;
    frames += [b frameLength];
    for (i = 0; i < [b frameLength]; i++)
      peak = fmaxf(peak, fabsf([b floatChannelData][0][i]));
  };
  if (![[AVSpeechSynthesisVoice speechVoices] count])
    {
      NSLog(@"SKIP: no eSpeak NG voices");
      RELEASE(s);
      RELEASE(observer);
      RELEASE(pool);
      return 0;
    }
  assert(voice && [AVSpeechSynthesisVoice voiceWithIdentifier: [voice identifier]] == voice);
  assert(![AVSpeechSynthesisVoice voiceWithLanguage: @"zz-XX"]);
  [s setDelegate: observer];
  [u setVoice: voice];
  [s writeUtterance: u toBufferCallback: collect];
  WAIT(observer->finished || observer->cancelled);
  NSLog(@"%@ frames=%lu peak=%f words=%lu error=%@", [voice name],
    (unsigned long)frames, peak, (unsigned long)observer->words, [s error]);
  assert(end == 1 && frames > 1000 && peak > 0 && observer->words >= 7);
  NSUInteger normal = frames;
  frames = 0;
  [u setRate: AVSpeechUtteranceMaximumSpeechRate];
  [s writeUtterance: u toBufferCallback: collect];
  WAIT(observer->finished == 2);
  assert(end == 2 && frames < normal);
  [u setRate: AVSpeechUtteranceDefaultSpeechRate];
  [s speakUtterance: u];
  if (argc > 1)
    {
      WAIT(observer->cancelled);
      assert([s error]);
    }
  else
    {
      [s speakUtterance: [AVSpeechUtterance speechUtteranceWithString: @"Queued"]];
      assert([s pauseSpeakingAtBoundary: AVSpeechBoundaryWord]);
      WAIT([s isPaused] && observer->paused);
      assert([s isSpeaking] && [s continueSpeaking]);
      assert([s stopSpeakingAtBoundary: AVSpeechBoundaryImmediate]);
      WAIT(observer->cancelled);
      assert(observer->started == 3 && observer->resumed == 1);
      [s speakUtterance: [AVSpeechUtterance speechUtteranceWithString: @"Go"]];
      [s speakUtterance: [AVSpeechUtterance speechUtteranceWithString: @"Now"]];
      WAIT(observer->finished == 4);
      assert(![s isSpeaking] && ![s error]);
    }
  [s setDelegate: nil];
  RELEASE(observer);
  RELEASE(s);
  RELEASE(pool);
  return 0;
}
