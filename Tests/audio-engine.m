/* SPDX-License-Identifier: LGPL-2.0-or-later */
#import <AVFoundation/AVFoundation.h>
#include <assert.h>
#include <math.h>

static AVAudioFormat *format;
static AVAudioPCMBuffer *buffer;

static AVAudioEngine *
engineWithSource(AVAudioNode *source, AVAudioNode *effect)
{
  AVAudioEngine *engine = AUTORELEASE([AVAudioEngine new]);
  NSError *error = nil;
  [engine attachNode: source];
  if (effect)
    {
      [engine attachNode: effect];
      [engine connect: source to: effect format: format];
    }
  [engine connect: effect ? effect : source to: [engine mainMixerNode] format: nil];
  assert([engine enableManualRenderingMode: AVAudioEngineManualRenderingModeOffline
     format: format maximumFrameCount: 2048 error: &error] && !error);
  return engine;
}

static float *
render(AVAudioEngine *engine, UInt32 count)
{
  NSError *error = nil;
  assert([engine renderOffline: count toBuffer: buffer error: &error]
    == AVAudioEngineManualRenderingStatusSuccess);
  assert(!error && [buffer frameLength] == count);
  return [buffer floatChannelData][0];
}

static AVAudioSourceNode *
impulse(void)
{
  return AUTORELEASE([[AVAudioSourceNode alloc] initWithFormat: format
    renderBlock: ^OSStatus(BOOL *silent, const AudioTimeStamp *time,
                           UInt32 frames, AudioBufferList *list) {
      assert(list->mNumberBuffers == 2 && list->mBuffers[0].mNumberChannels == 1);
      assert(list->mBuffers[1].mDataByteSize == frames * sizeof(float));
      assert(time->mFlags & kAudioTimeStampSampleTimeValid);
      if (!time->mSampleTime) ((float *)list->mBuffers[0].mData)[0] = 1;
      return noErr;
    }]);
}

static void
testGraph(void)
{
  AVAudioSourceNode *first = impulse();
  AVAudioMixerNode *sub = AUTORELEASE([AVAudioMixerNode new]);
  AVAudioEngine *engine = engineWithSource(first, sub);
  AVAudioSourceNode *second = impulse();
  NSError *error = nil;
  BOOL rejected = NO;
  AVAudioUnitDelay *delay = AUTORELEASE([AVAudioUnitDelay new]);
  [engine attachNode: delay];
  [engine connect: sub to: delay format: nil];
  @try { [engine connect: delay to: sub format: nil]; }
  @catch (NSException *e) { rejected = [[e name] isEqual: NSInvalidArgumentException]; }
  assert(rejected);
  [engine detachNode: delay];
  assert(![delay engine]);
  [engine connect: sub to: [engine mainMixerNode] format: nil];
  [engine attachNode: second];
  [engine connect: second to: sub format: nil];
  assert([sub numberOfInputs] == 2 && [sub inputFormatForBus: 0] == format);
  assert([[engine attachedNodes] count] == 4);
  [sub setOutputVolume: 0.5];
  [[engine mainMixerNode] setOutputVolume: 0.25];
  assert([engine startAndReturnError: &error] && !error);
  assert(render(engine, 32)[0] == 0.25f);
  assert([buffer floatChannelData][1][0] == 0);
  assert(render(engine, 16)[0] == 0 && [engine manualRenderingSampleTime] == 48);
  assert([engine renderOffline: 2049 toBuffer: buffer error: &error] ==
    AVAudioEngineManualRenderingStatusError && error && ![buffer frameLength]);
  [engine pause];
  assert(![engine isRunning]);
  assert([engine startAndReturnError: &error]);
  assert(render(engine, 16)[0] == 0 && [engine manualRenderingSampleTime] == 64);
  [engine reset];
  assert(render(engine, 1)[0] == 0.25f);
  [engine stop];
  [engine disconnectNodeInput: sub];
  assert(![engine startAndReturnError: &error] && error && ![engine isRunning]);
  [engine connect: first to: sub format: AUTORELEASE([[AVAudioFormat alloc]
    initStandardFormatWithSampleRate: 44100 channels: 1])];
  assert(![engine startAndReturnError: &error] && error);
}

static void
testDelay(void)
{
  AVAudioUnitDelay *delay = AUTORELEASE([AVAudioUnitDelay new]);
  AVAudioEngine *engine = engineWithSource(impulse(), delay);
  AUAudioUnit *unit = [delay AUAudioUnit];
  NSDictionary *state;
  float *samples;
  [delay setDelayTime: 0.001];
  [delay setWetDryMix: 100];
  [delay setFeedback: 50];
  state = [unit fullState];
  [[[unit parameterTree] parameterWithAddress: 2] setValue: 500 originator: nil];
  assert([delay feedback] == 100);
  [unit setFullState: state];
  assert([delay feedback] == 50);
  assert([engine startAndReturnError: NULL]);
  samples = render(engine, 6);
  assert(samples[0] == 0 && samples[5] == 0);
  [engine pause];
  assert([engine startAndReturnError: NULL]);
  samples = render(engine, 20);
  assert(samples[2] == 1 && samples[10] == 0.5f && samples[18] == 0.25f);
  assert([buffer floatChannelData][1][2] == 0);
  [engine reset];
  [delay setBypass: YES];
  samples = render(engine, 32);
  assert(samples[0] == 1 && samples[8] == 0);
  [engine stop];
}

static void
testEQ(void)
{
  AVAudioUnitEQ *eq = AUTORELEASE([[AVAudioUnitEQ alloc] initWithNumberOfBands: 2]);
  AVAudioUnitEQFilterParameters *band = [[eq bands] firstObject];
  AVAudioEngine *engine = engineWithSource(impulse(), eq);
  float *samples;
  double sum = 0, alternating = 0;
  int i;
  [eq setGlobalGain: -6.0206f];
  assert([engine startAndReturnError: NULL]);
  assert(fabs(render(engine, 4)[0] - 0.5) < 0.0001);
  [engine reset];
  [band setFilterType: AVAudioUnitEQFilterTypeLowPass];
  [band setFrequency: 400];
  [band setBypass: NO];
  samples = render(engine, 256);
  for (i = 0; i < 256; i++)
    {
      sum += samples[i];
      alternating += (i % 2 ? -1 : 1) * samples[i];
    }
  assert(fabs(sum - 0.5) < 0.0001 && fabs(alternating) < 0.0001);
  [engine stop];
}

static void
testReverb(void)
{
  AVAudioUnitReverb *room = AUTORELEASE([AVAudioUnitReverb new]);
  AVAudioEngine *engine = engineWithSource(impulse(), room);
  float *samples;
  int i;
  double energy = 0;
  [room setWetDryMix: 100];
  [room loadFactoryPreset: AVAudioUnitReverbPresetMediumHall];
  assert([engine startAndReturnError: NULL]);
  samples = render(engine, 2048);
  assert(samples[0] == 0);
  for (i = 0; i < 2048; i++)
    {
      energy += samples[i] * samples[i];
      assert(![buffer floatChannelData][1][i]);
    }
  assert(energy > 0 && isfinite(energy));
  [engine reset];
  samples = render(engine, 128);
  for (i = 0; i < 128; i++) assert(samples[i] == 0);
  [engine stop];
}

static void
testUnits(void)
{
  AVAudioUnitComponentManager *manager = [AVAudioUnitComponentManager sharedAudioUnitComponentManager];
  NSArray *units = [manager componentsPassingTest: ^BOOL(AVAudioUnitComponent *c, BOOL *stop) {
    return [[c name] isEqual: @"Delay"];
  }];
  AudioComponentDescription d = [[units firstObject] audioComponentDescription];
  __block int calls = 0;
  AVAudioUnitMIDIInstrument *instrument = AUTORELEASE([AVAudioUnitMIDIInstrument new]);
  AVAudioEngine *engine = engineWithSource(instrument, nil);
  AUScheduleMIDIEventBlock schedule = [[instrument AUAudioUnit] scheduleMIDIEventBlock];
  UInt8 noteOff[] = { 0x80, 69, 0 };
  float *samples;
  assert([units count] == 1 && [[manager componentsMatchingDescription: d] count] == 1);
  [AVAudioUnit instantiateWithComponentDescription: d options: 0
    completionHandler: ^(AVAudioUnit *unit, NSError *error) {
      assert(!error && [unit isKindOfClass: [AVAudioUnitDelay class]]);
      calls++;
    }];
  d.componentSubType = 42;
  [AVAudioUnit instantiateWithComponentDescription: d options: 0
    completionHandler: ^(AVAudioUnit *unit, NSError *error) {
      assert(!unit && error);
      calls++;
    }];
  assert(calls == 2 && schedule);
  [instrument sendMIDIEvent: 0x90 data1: 69 data2: 127];
  schedule(16, 0, sizeof(noteOff), noteOff);
  assert([engine startAndReturnError: NULL]);
  samples = render(engine, 32);
  assert(samples[1] > 0 && samples[15] != 0 && samples[16] == 0 && samples[31] == 0);
  [engine stop];
}

static void
testCallback(BOOL live, BOOL device)
{
  __block int calls = 0;
  NSError *error = nil;
  AVAudioSourceNode *source = AUTORELEASE([[AVAudioSourceNode alloc]
    initWithRenderBlock: ^OSStatus(BOOL *silent, const AudioTimeStamp *time,
      UInt32 frames, AudioBufferList *list) {
      int call = __atomic_add_fetch(&calls, 1, __ATOMIC_RELAXED);
      ((float *)list->mBuffers[0].mData)[0] = 1;
      *silent = YES;
      return call == 3 ? -42 : noErr;
    }]);
  AVAudioEngine *engine = engineWithSource(source, nil);
  if (live)
    {
      [engine disableManualRenderingMode];
      if (!device)
        {
          assert(![engine startAndReturnError: &error] && error && ![engine isRunning]);
          return;
        }
      assert([engine startAndReturnError: &error]);
      for (int i = 0; i < 300 && [engine isRunning]; i++)
        [NSThread sleepForTimeInterval: 0.01];
      assert([engine lastRenderStatus] == -42 && ![engine isRunning]);
    }
  else
    {
      assert([engine startAndReturnError: &error]);
      assert(!render(engine, 8)[0] && !render(engine, 8)[0]);
      assert([engine renderOffline: 8 toBuffer: buffer error: &error] ==
        AVAudioEngineManualRenderingStatusError && error && ![buffer frameLength]);
    }
  [engine stop];
  assert(calls == 3);
}

int main(int argc, char **argv)
{
  CREATE_AUTORELEASE_POOL(pool);
  format = [[AVAudioFormat alloc] initStandardFormatWithSampleRate: 8000 channels: 2];
  buffer = [[AVAudioPCMBuffer alloc] initWithPCMFormat: format frameCapacity: 2048];
  if (argc == 1)
    {
      testGraph();
      testDelay();
      testEQ();
      testReverb();
      testUnits();
      testCallback(NO, NO);
    }
  else testCallback(YES, !strcmp(argv[1], "live"));
  NSLog(@"PASS: audio engine %s", argc == 1 ? "offline" : argv[1]);
  RELEASE(buffer);
  RELEASE(format);
  RELEASE(pool);
  return 0;
}
