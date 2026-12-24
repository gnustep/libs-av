/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVAudioUnit.h>
#import <AVFoundation/AVError.h>
#import "GSAVAudioGraphPrivate.h"
#include <math.h>

@implementation AUParameter
- (id) initWithAddress: (uint64_t)address name: (NSString *)name
                  unit: (NSString *)unit minimum: (float)minimum
               maximum: (float)maximum value: (float)value
{
  if ((self = [super init]))
    {
      _address = address;
      _identifier = [name copy];
      _name = [name copy];
      _unit = [unit copy];
      _minimum = minimum;
      _maximum = maximum;
      _value = value;
    }
  return self;
}
- (uint64_t) address { return _address; }
- (NSString *) displayName { return _name; }
- (NSString *) identifier { return _identifier; }
- (NSString *) unitName { return _unit; }
- (float) minValue { return _minimum; }
- (float) maxValue { return _maximum; }

- (float) value
{
  float value;
  __atomic_load(&_value, &value, __ATOMIC_RELAXED);
  return value;
}

- (void) setValue: (AUValue)value
{
  if (!isfinite(value)) return;
  value = fmaxf(_minimum, fminf(_maximum, value));
  __atomic_store(&_value, &value, __ATOMIC_RELAXED);
}

- (void) setValue: (AUValue)value originator: (id)originator
{
  [self setValue: value];
}

- (void) dealloc
{
  RELEASE(_identifier);
  RELEASE(_name);
  RELEASE(_unit);
  DEALLOC
}
@end

@implementation AUParameterTree
- (id) init
{
  if ((self = [super init])) _parameters = [NSMutableArray new];
  return self;
}

- (AUParameter *) add: (NSString *)name unit: (NSString *)unit
                  min: (float)minimum max: (float)maximum initial: (float)value
{
  AUParameter *p = [[AUParameter alloc] initWithAddress: [_parameters count]
    name: name unit: unit minimum: minimum maximum: maximum value: value];
  [_parameters addObject: p];
  RELEASE(p);
  return [_parameters lastObject];
}

- (NSArray *) allParameters { return AUTORELEASE([_parameters copy]); }

- (AUParameter *) parameterWithAddress: (uint64_t)address
{
  return address < [_parameters count] ? [_parameters objectAtIndex: address] : nil;
}

- (void) dealloc
{
  RELEASE(_parameters);
  DEALLOC
}
@end

@implementation AUAudioUnit
- (id) init
{
  if ((self = [super init])) _tree = [AUParameterTree new];
  return self;
}

- (NSDictionary *) fullState
{
  NSMutableDictionary *state = [NSMutableDictionary dictionary];
  AUParameter *parameter;
  for (parameter in [_tree allParameters])
    [state setObject: [NSNumber numberWithFloat: [parameter value]]
             forKey: [parameter identifier]];
  return [NSDictionary dictionaryWithDictionary: state];
}

- (void) setFullState: (NSDictionary *)state
{
  AUParameter *parameter;
  for (parameter in [_tree allParameters])
    {
      NSNumber *number = [state objectForKey: [parameter identifier]];
      if ([number isKindOfClass: [NSNumber class]]) [parameter setValue: [number floatValue]];
    }
}

- (AUParameterTree *) parameterTree { return _tree; }
- (AUScheduleMIDIEventBlock) scheduleMIDIEventBlock { return _schedule; }
- (void) _setSchedule: (AUScheduleMIDIEventBlock)block
{
  _schedule = Block_copy(block);
}

- (void) requestViewControllerWithCompletionHandler: (GSAVUnitViewCompletion)handler
{
  if (handler) CALL_NON_NULL_BLOCK(handler, nil);
}

- (void) dealloc
{
  if (_schedule) Block_release(_schedule);
  RELEASE(_tree);
  DEALLOC
}
@end

static const struct
{
  NSString *name, *className;
  UInt32 type, subtype;
} components[] = {
  { @"Equalizer", @"AVAudioUnitEQ", kAudioUnitType_Effect, kAudioUnitSubType_NBandEQ },
  { @"Delay", @"AVAudioUnitDelay", kAudioUnitType_Effect, kAudioUnitSubType_Delay },
  { @"Reverb", @"AVAudioUnitReverb", kAudioUnitType_Effect, kAudioUnitSubType_Reverb2 },
  { @"Sine", @"AVAudioUnitMIDIInstrument", kAudioUnitType_MusicDevice, 0x73696e65 }
};
#define ComponentCount (sizeof(components) / sizeof(components[0]))

static BOOL
componentMatches(NSUInteger i, AudioComponentDescription d)
{
  return (!d.componentType || d.componentType == components[i].type)
    && (!d.componentSubType || d.componentSubType == components[i].subtype)
    && (!d.componentManufacturer || d.componentManufacturer == 0x474e5573)
    && !(d.componentFlags & d.componentFlagsMask);
}

@implementation AVAudioUnitComponent
- (id) initWithIndex: (NSUInteger)index
{
  if ((self = [super init])) _index = index;
  return self;
}
- (AudioComponentDescription) audioComponentDescription
{
  AudioComponentDescription d = { components[_index].type,
    components[_index].subtype, 0x474e5573, 0, 0 };
  return d;
}
- (NSString *) name { return components[_index].name; }
- (NSString *) manufacturerName { return @"GNUstep"; }
- (NSString *) versionString { return @"1.0"; }
- (BOOL) hasCustomView { return NO; }
- (BOOL) isSandboxSafe { return NO; }
- (BOOL) passesAUVal { return NO; }
- (NSDictionary *) configurationDictionary
{
  return [NSDictionary dictionaryWithObjectsAndKeys: [self name], @"name",
    [self manufacturerName], @"manufacturer", [self versionString], @"version", nil];
}
@end

@implementation AVAudioUnitComponentManager
+ (AVAudioUnitComponentManager *) sharedAudioUnitComponentManager
{
  static AVAudioUnitComponentManager *manager;
  @synchronized(self)
    {
      if (!manager) manager = [self new];
    }
  return manager;
}

- (NSArray *) _components: (AudioComponentDescription)d test: (GSAVComponentTest)test
{
  NSMutableArray *result = [NSMutableArray array];
  BOOL stop = NO;
  NSUInteger i;
  for (i = 0; i < ComponentCount && !stop; i++)
    if (componentMatches(i, d))
      {
        AVAudioUnitComponent *component = AUTORELEASE(
          [[AVAudioUnitComponent alloc] initWithIndex: i]);
        if (!test || CALL_NON_NULL_BLOCK(test, component, &stop)) [result addObject: component];
      }
  return result;
}

- (NSArray *) componentsPassingTest: (GSAVComponentTest)test
{
  AudioComponentDescription any = { 0 };
  return [self _components: any test: test];
}

- (NSArray *) componentsMatchingDescription: (AudioComponentDescription)d
{
  return [self _components: d test: NULL];
}
@end

@implementation AVAudioUnit
- (id) init
{
  if ((self = [super init])) _unit = [AUAudioUnit new];
  return self;
}

+ (void) instantiateWithComponentDescription: (AudioComponentDescription)d
                                     options: (NSUInteger)options
                           completionHandler: (GSAVUnitCompletion)handler
{
  AVAudioUnit *unit = nil;
  NSError *error = nil;
  NSUInteger i;
  if (!handler) return;
  if (!options && d.componentSubType)
    for (i = 0; i < ComponentCount; i++)
      if (componentMatches(i, d))
        {
          unit = AUTORELEASE([NSClassFromString(components[i].className) new]);
          break;
        }
  if (!unit)
    error = [NSError errorWithDomain: AVFoundationErrorDomain
      code: AVErrorOperationNotSupportedForAsset userInfo:
        [NSDictionary dictionaryWithObject: @"Unsupported audio unit or instantiation option"
                                    forKey: NSLocalizedDescriptionKey]];
  CALL_NON_NULL_BLOCK(handler, unit, error);
}
- (AUAudioUnit *) AUAudioUnit { return _unit; }
- (AUParameter *) _parameter: (NSUInteger)index
{
  return [[_unit parameterTree] parameterWithAddress: index];
}
- (void) dealloc
{
  RELEASE(_unit);
  DEALLOC
}
@end

@implementation AVAudioUnitEffect
- (id) init
{
  if ((self = [super init]))
    [[_unit parameterTree] add: @"bypass" unit: @"boolean" min: 0 max: 1 initial: 0];
  return self;
}
- (BOOL) bypass { return [[self _parameter: 0] value] >= 0.5f; }
- (void) setBypass: (BOOL)value { [[self _parameter: 0] setValue: value]; }
@end

@implementation AVAudioUnitEQFilterParameters
- (id) init
{
  return [self initWithTree: AUTORELEASE([AUParameterTree new]) index: 0];
}

- (id) initWithTree: (AUParameterTree *)tree index: (NSUInteger)index
{
  if ((self = [super init]))
    {
      NSString *prefix = [NSString stringWithFormat: @"band%lu.", (unsigned long)index];
      _type = RETAIN([tree add: [prefix stringByAppendingString: @"type"]
        unit: @"index" min: 0 max: 10 initial: 0]);
      _frequency = RETAIN([tree add: [prefix stringByAppendingString: @"frequency"]
        unit: @"Hz" min: 20 max: 192000 initial: 1000]);
      _bandwidth = RETAIN([tree add: [prefix stringByAppendingString: @"bandwidth"]
        unit: @"octaves" min: 0.05 max: 5 initial: 1]);
      _gain = RETAIN([tree add: [prefix stringByAppendingString: @"gain"]
        unit: @"dB" min: -96 max: 24 initial: 0]);
      _bypass = RETAIN([tree add: [prefix stringByAppendingString: @"bypass"]
        unit: @"boolean" min: 0 max: 1 initial: 1]);
    }
  return self;
}

- (AVAudioUnitEQFilterType) filterType { return (int)[_type value]; }
- (void) setFilterType: (AVAudioUnitEQFilterType)value { [_type setValue: value]; }
- (float) frequency { return [_frequency value]; }
- (void) setFrequency: (float)value { [_frequency setValue: value]; }
- (float) gain { return [_gain value]; }
- (void) setGain: (float)value { [_gain setValue: value]; }
- (float) bandwidth { return [_bandwidth value]; }
- (void) setBandwidth: (float)value { [_bandwidth setValue: value]; }
- (BOOL) bypass { return [_bypass value] >= 0.5f; }
- (void) setBypass: (BOOL)value { [_bypass setValue: value]; }

- (BOOL) prepareChannels: (UInt32)channels
{
  free(_history);
  _history = channels ? calloc(2 * channels, sizeof(double)) : NULL;
  return _history != NULL;
}

- (void) clearChannels: (UInt32)channels
{
  if (_history) memset(_history, 0, 2 * channels * sizeof(double));
}

/* Normalized biquad, transposed direct form II. Keep separate state for
 * each channel across buffers and update coefficients once per block. */
- (void) apply: (AVAudioPCMBuffer *)buffer
{
  double rate = [[buffer format] sampleRate];
  double w = 2 * M_PI * fmin([self frequency] / rate, 0.499);
  double c = cos(w), s = sin(w);
  double a = pow(10, [self gain] / 40.0);
  double alpha = s * sinh(M_LN2 * 0.5 * [self bandwidth]);
  double b0, b1, b2, a0, a1, a2;
  UInt32 channel, i, frames = [buffer frameLength];
  AVAudioUnitEQFilterType type = [self filterType];

  if ([self bypass]) return;
  if (type == AVAudioUnitEQFilterTypeLowPass || type == AVAudioUnitEQFilterTypeHighPass
      || type == AVAudioUnitEQFilterTypeLowShelf || type == AVAudioUnitEQFilterTypeHighShelf)
    alpha = s * M_SQRT1_2;
  a0 = 1 + alpha;
  a1 = -2 * c;
  a2 = 1 - alpha;
  switch (type)
    {
      case AVAudioUnitEQFilterTypeLowPass:
      case AVAudioUnitEQFilterTypeResonantLowPass:
        b0 = b2 = (1 - c) / 2; b1 = 1 - c;
        break;
      case AVAudioUnitEQFilterTypeHighPass:
      case AVAudioUnitEQFilterTypeResonantHighPass:
        b0 = b2 = (1 + c) / 2; b1 = -1 - c;
        break;
      case AVAudioUnitEQFilterTypeBandPass:
        b0 = alpha; b1 = 0; b2 = -alpha;
        break;
      case AVAudioUnitEQFilterTypeBandStop:
        b0 = b2 = 1; b1 = a1;
        break;
      case AVAudioUnitEQFilterTypeParametric:
        b0 = 1 + alpha * a; b1 = a1; b2 = 1 - alpha * a;
        a0 = 1 + alpha / a; a2 = 1 - alpha / a;
        break;
      default:
        {
          double sign = (type == AVAudioUnitEQFilterTypeLowShelf ||
            type == AVAudioUnitEQFilterTypeResonantLowShelf) ? 1 : -1;
          double p = a + 1, m = a - 1, r = 2 * sqrt(a) * alpha;
          b0 = a * (p - sign * m * c + r);
          b1 = 2 * a * (sign * m - p * c);
          b2 = a * (p - sign * m * c - r);
          a0 = p + sign * m * c + r;
          a1 = -2 * (sign * m + p * c);
          a2 = p + sign * m * c - r;
        }
    }
  b0 /= a0; b1 /= a0; b2 /= a0; a1 /= a0; a2 /= a0;
  for (channel = 0; channel < [[buffer format] channelCount]; channel++)
    {
      float *data = [buffer floatChannelData][channel];
      double *z = _history + 2 * channel;
      for (i = 0; i < frames; i++)
        {
          double x = data[i], y = b0 * x + z[0];
          z[0] = b1 * x - a1 * y + z[1];
          z[1] = b2 * x - a2 * y;
          data[i] = y;
        }
    }
}

- (void) dealloc
{
  free(_history);
  RELEASE(_type);
  RELEASE(_frequency);
  RELEASE(_gain);
  RELEASE(_bandwidth);
  RELEASE(_bypass);
  DEALLOC
}
@end

@implementation AVAudioUnitEQ
- (id) init { return [self initWithNumberOfBands: 1]; }
- (id) initWithNumberOfBands: (NSUInteger)count
{
  if ((self = [super init]))
    {
      AUParameterTree *tree = [_unit parameterTree];
      NSMutableArray *bands = [NSMutableArray arrayWithCapacity: count];
      NSUInteger i;
      [tree add: @"globalGain" unit: @"dB" min: -96 max: 24 initial: 0];
      for (i = 0; i < count; i++)
        [bands addObject: AUTORELEASE([[AVAudioUnitEQFilterParameters alloc]
          initWithTree: tree index: i])];
      _bands = [bands copy];
    }
  return self;
}
- (NSArray *) bands { return _bands; }
- (float) globalGain { return [[self _parameter: 1] value]; }
- (void) setGlobalGain: (float)value { [[self _parameter: 1] setValue: value]; }

- (BOOL) _prepareProcessing: (AVAudioFormat *)format
{
  AVAudioUnitEQFilterParameters *band;
  for (band in _bands)
    if (![band prepareChannels: [format channelCount]]) return NO;
  return YES;
}

- (void) _releaseProcessing
{
  AVAudioUnitEQFilterParameters *band;
  for (band in _bands) [band prepareChannels: 0];
  [super _releaseProcessing];
}

- (void) reset
{
  AVAudioUnitEQFilterParameters *band;
  [super reset];
  for (band in _bands) [band clearChannels: [[_scratch format] channelCount]];
}

- (OSStatus) _process: (AVAudioPCMBuffer *)buffer atTime: (const AudioTimeStamp *)time
{
  AVAudioUnitEQFilterParameters *band;
  float gain;
  UInt32 c, i, frames = [buffer frameLength];
  if ([self bypass]) return noErr;
  for (band in _bands) [band apply: buffer];
  gain = powf(10, [self globalGain] / 20);
  if (gain != 1)
    for (c = 0; c < [[buffer format] channelCount]; c++)
      {
        float *data = [buffer floatChannelData][c];
        for (i = 0; i < frames; i++) data[i] *= gain;
      }
  return noErr;
}

- (void) dealloc
{
  RELEASE(_bands);
  DEALLOC
}
@end

@implementation AVAudioUnitDelay
- (id) init
{
  if ((self = [super init]))
    {
      AUParameterTree *tree = [_unit parameterTree];
      [tree add: @"delayTime" unit: @"s" min: 0 max: 2 initial: 1];
      [tree add: @"feedback" unit: @"%" min: -100 max: 100 initial: 50];
      [tree add: @"wetDryMix" unit: @"%" min: 0 max: 100 initial: 50];
      [tree add: @"lowPassCutoff" unit: @"Hz" min: 10 max: 22050 initial: 15000];
    }
  return self;
}

- (NSTimeInterval) delayTime { return [[self _parameter: 1] value]; }
- (void) setDelayTime: (NSTimeInterval)value { [[self _parameter: 1] setValue: value]; }
- (float) feedback { return [[self _parameter: 2] value]; }
- (void) setFeedback: (float)value { [[self _parameter: 2] setValue: value]; }
- (float) wetDryMix { return [[self _parameter: 3] value]; }
- (void) setWetDryMix: (float)value { [[self _parameter: 3] setValue: value]; }
- (float) lowPassCutoff { return [[self _parameter: 4] value]; }
- (void) setLowPassCutoff: (float)value { [[self _parameter: 4] setValue: value]; }

- (BOOL) _prepareProcessing: (AVAudioFormat *)format
{
  _capacity = 2 * [format sampleRate] + 1;
  _cursor = 0;
  _line = calloc(_capacity * [format channelCount], sizeof(float));
  _filtered = calloc([format channelCount], sizeof(float));
  return _line && _filtered;
}

- (void) reset
{
  UInt32 channels = [[_scratch format] channelCount];
  [super reset];
  if (_line) memset(_line, 0, _capacity * channels * sizeof(float));
  if (_filtered) memset(_filtered, 0, channels * sizeof(float));
  _cursor = 0;
}

- (OSStatus) _process: (AVAudioPCMBuffer *)buffer atTime: (const AudioTimeStamp *)time
{
  double rate = [[buffer format] sampleRate];
  UInt32 delay = lrint([self delayTime] * rate);
  float mix = [self wetDryMix] / 100, feedback = [self feedback] / 100;
  double cutoff = [self lowPassCutoff];
  float alpha = cutoff >= rate / 2 ? 1 : 1 - exp(-2 * M_PI * cutoff / rate);
  UInt32 c, i, frames = [buffer frameLength];

  if ([self bypass]) return noErr;
  for (c = 0; c < [[buffer format] channelCount]; c++)
    {
      float *line = _line + c * _capacity, *data = [buffer floatChannelData][c];
      UInt32 write = _cursor, read = (write + _capacity - delay) % _capacity;
      float filtered = _filtered[c];
      for (i = 0; i < frames; i++)
        {
          float dry = data[i], wet = delay ? line[read] : dry;
          filtered += alpha * (wet - filtered);
          line[write] = dry + feedback * filtered;
          data[i] = dry + mix * (wet - dry);
          if (++read == _capacity) read = 0;
          if (++write == _capacity) write = 0;
        }
      _filtered[c] = filtered;
    }
  _cursor = (_cursor + frames) % _capacity;
  return noErr;
}

- (void) _releaseProcessing
{
  free(_line);
  free(_filtered);
  _line = _filtered = NULL;
  [super _releaseProcessing];
}
@end

/* Four parallel feedback combs and two serial all-pass diffusers. The
 * preset controls path length and the time to decay by 60 dB. */
static const struct { float scale, decay; } rooms[] = {
  { 0.45, 0.35 }, { 0.65, 0.6 }, { 0.85, 0.95 }, { 1, 1.6 },
  { 1.35, 2.6 }, { 0.55, 1.9 }, { 0.73, 1.3 }, { 0.91, 1.8 },
  { 1.65, 4.5 }, { 0.93, 1.1 }, { 1.14, 1.9 }, { 1.2, 2.2 }, { 1.5, 3 }
};

@implementation AVAudioUnitReverb
- (id) init
{
  if ((self = [super init]))
    {
      AUParameterTree *tree = [_unit parameterTree];
      [tree add: @"wetDryMix" unit: @"%" min: 0 max: 100 initial: 50];
      [tree add: @"preset" unit: @"index" min: 0 max: AVAudioUnitReverbPresetLargeHall2
        initial: AVAudioUnitReverbPresetMediumHall];
    }
  return self;
}
- (void) loadFactoryPreset: (AVAudioUnitReverbPreset)preset
{
  [[self _parameter: 2] setValue: preset];
}
- (float) wetDryMix { return [[self _parameter: 1] value]; }
- (void) setWetDryMix: (float)value { [[self _parameter: 1] setValue: value]; }

- (BOOL) _prepareProcessing: (AVAudioFormat *)format
{
  _capacity = ceil([format sampleRate] * 0.08) + 1;
  _cursor = 0;
  _lines = calloc(6 * _capacity * [format channelCount], sizeof(float));
  return _lines != NULL;
}

- (void) reset
{
  [super reset];
  if (_lines) memset(_lines, 0, 6 * _capacity * [[_scratch format] channelCount] * sizeof(float));
  _cursor = 0;
}

- (OSStatus) _process: (AVAudioPCMBuffer *)buffer atTime: (const AudioTimeStamp *)time
{
  static const double seconds[] = { 0.0297, 0.0371, 0.0411, 0.0437, 0.005, 0.0017 };
  UInt32 c, i, j, frames = [buffer frameLength];
  unsigned preset = [[self _parameter: 2] value];
  double rate = [[buffer format] sampleRate];
  float wet = [self wetDryMix] / 100;
  if ([self bypass]) return noErr;
  for (c = 0; c < [[buffer format] channelCount]; c++)
    {
      float *data = [buffer floatChannelData][c], *line[6], feedback[4];
      UInt32 read[6], write = _cursor;
      for (j = 0; j < 6; j++)
        {
          double length = seconds[j] * rooms[preset].scale + (c % 2) * 0.00053;
          UInt32 delay = MAX(1, (UInt32)lrint(length * rate));
          line[j] = _lines + (6 * c + j) * _capacity;
          read[j] = (write + _capacity - delay) % _capacity;
          if (j < 4) feedback[j] = pow(0.001, length / rooms[preset].decay);
        }
      for (i = 0; i < frames; i++)
        {
          float v = 0;
          for (j = 0; j < 4; j++)
            {
              float echo = line[j][read[j]];
              line[j][write] = data[i] + feedback[j] * echo;
              v += echo * 0.25f;
            }
          for (; j < 6; j++)
            {
              float delayed = line[j][read[j]];
              float input = v + delayed * 0.5f;
              line[j][write] = input;
              v = delayed - input * 0.5f;
            }
          data[i] += wet * (v - data[i]);
          for (j = 0; j < 6; j++) if (++read[j] == _capacity) read[j] = 0;
          if (++write == _capacity) write = 0;
        }
    }
  _cursor = (_cursor + frames) % _capacity;
  return noErr;
}

- (void) _releaseProcessing
{
  free(_lines);
  _lines = NULL;
  [super _releaseProcessing];
}
@end

/* Keep the scheduler independent of the node so a retained schedule block
 * cannot create a retain cycle. Messages are ordered by absolute frame. */
typedef struct
{
  AUEventSampleTime time;
  UInt8 status, key, velocity;
} GSAVNote;

@interface GSAVSineSynth : NSObject
{
  NSMutableData *_events;
  double _phase[128], _step[128];
  float _level[128];
  double _rate;
}
- (void) schedule: (AUEventSampleTime)time bytes: (const UInt8 *)bytes length: (NSInteger)length;
- (void) render: (AVAudioPCMBuffer *)buffer start: (AVAudioFramePosition)start;
- (void) reset;
@end

@implementation GSAVSineSynth
- (id) init
{
  if ((self = [super init])) _events = [NSMutableData new];
  return self;
}

- (void) schedule: (AUEventSampleTime)time bytes: (const UInt8 *)bytes length: (NSInteger)length
{
  if (!bytes || length < 3) return;
  @synchronized(self)
    {
      GSAVNote note = { time, bytes[0] & 0xf0, bytes[1] & 127, bytes[2] & 127 };
      NSUInteger n = [_events length] / sizeof(note);
      GSAVNote *list;
      [_events increaseLengthBy: sizeof(note)];
      list = [_events mutableBytes];
      while (n && list[n - 1].time > time)
        {
          list[n] = list[n - 1];
          n--;
        }
      list[n] = note;
    }
}

- (void) render: (AVAudioPCMBuffer *)buffer start: (AVAudioFramePosition)start
{
  @synchronized(self)
    {
      GSAVNote *list = [_events mutableBytes];
      NSUInteger n = [_events length] / sizeof(GSAVNote), event = 0;
      UInt32 i, k, c, frames = [buffer frameLength];
      double rate = [[buffer format] sampleRate];
      float **data = [buffer floatChannelData];
      if (rate != _rate)
        {
          _rate = rate;
          for (k = 0; k < 128; k++)
            _step[k] = 2 * M_PI * 440 * exp2(((int)k - 69) / 12.0) / rate;
        }
      for (i = 0; i < frames; i++)
        {
          float value = 0;
          while (event < n && list[event].time <= start + i)
            {
              GSAVNote note = list[event++];
              if (note.status == 0x90)
                {
                  _level[note.key] = note.velocity / 508.0f;
                  _phase[note.key] = 0;
                }
              else if (note.status == 0x80) _level[note.key] = 0;
              else if (note.status == 0xb0 && (note.key == 120 || note.key == 123))
                memset(_level, 0, sizeof(_level));
            }
          for (k = 0; k < 128; k++)
            if (_level[k] && _step[k] < M_PI)
              {
                value += _level[k] * sin(_phase[k]);
                _phase[k] += _step[k];
                if (_phase[k] >= 2 * M_PI) _phase[k] -= 2 * M_PI;
              }
          data[0][i] = value;
        }
      for (c = 1; c < [[buffer format] channelCount]; c++)
        memcpy(data[c], data[0], frames * sizeof(float));
      if (event)
        [_events replaceBytesInRange: NSMakeRange(0, event * sizeof(GSAVNote))
                          withBytes: NULL length: 0];
    }
}

- (void) reset
{
  @synchronized(self)
    {
      [_events setLength: 0];
      memset(_level, 0, sizeof(_level));
    }
}

- (void) dealloc
{
  RELEASE(_events);
  DEALLOC
}
@end

@implementation AVAudioUnitMIDIInstrument
- (id) init
{
  if ((self = [super init]))
    {
      GSAVSineSynth *synth = [GSAVSineSynth new];
      _synth = synth;
#ifdef __BLOCKS__
      [_unit _setSchedule: ^(AUEventSampleTime time, UInt8 cable,
                              NSInteger length, const UInt8 *bytes) {
        [synth schedule: time bytes: bytes length: length];
      }];
#endif
    }
  return self;
}
- (BOOL) _isSource { return YES; }

- (void) sendMIDIEvent: (UInt8)status data1: (UInt8)d1 data2: (UInt8)d2
{
  UInt8 data[] = { status, d1, d2 };
  [_synth schedule: AUEventSampleTimeImmediate bytes: data length: 3];
}

- (void *) audioUnit { return NULL; }
- (void) reset
{
  [super reset];
  [_synth reset];
}
- (OSStatus) _process: (AVAudioPCMBuffer *)buffer atTime: (const AudioTimeStamp *)time
{
  [_synth render: buffer start: time->mSampleTime];
  return noErr;
}
- (void) dealloc
{
  RELEASE(_synth);
  DEALLOC
}
@end
