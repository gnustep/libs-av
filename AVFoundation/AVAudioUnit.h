/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVAudioUnit_h_GNUSTEP_INCLUDE
#define _AVAudioUnit_h_GNUSTEP_INCLUDE

#import <Foundation/NSObject.h>
#import <Foundation/NSArray.h>
#import <Foundation/NSDictionary.h>
#import <Foundation/NSException.h>
#import <Foundation/NSDate.h>
#import <AVFoundation/AVAudioEngine.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

typedef struct AudioComponentDescription
{
  UInt32 componentType;
  UInt32 componentSubType;
  UInt32 componentManufacturer;
  UInt32 componentFlags;
  UInt32 componentFlagsMask;
} AudioComponentDescription;

enum
{
  kAudioUnitType_MusicDevice = 0x61756d75,
  kAudioComponentInstantiation_LoadOutOfProcess = 1
};

typedef long long AUEventSampleTime;
typedef float AUValue;
@class AVAudioUnit, AVAudioUnitComponent;
DEFINE_BLOCK_TYPE(AUScheduleMIDIEventBlock, void, AUEventSampleTime, UInt8,
                  NSInteger, const UInt8 *);
DEFINE_BLOCK_TYPE(GSAVUnitCompletion, void, AVAudioUnit *, NSError *);
DEFINE_BLOCK_TYPE(GSAVUnitViewCompletion, void, id);
DEFINE_BLOCK_TYPE(GSAVComponentTest, BOOL, AVAudioUnitComponent *, BOOL *);

enum
{
  kAudioUnitType_Effect = 0x61756678,
  kAudioUnitSubType_Delay = 0x64656c79,
  kAudioUnitSubType_NBandEQ = 0x6e626571,
  kAudioUnitSubType_Reverb2 = 0x72766232,
  AUEventSampleTimeImmediate = -1
};

/** A live control shared by the unit and its parameter tree. */
@interface AUParameter : NSObject
{
  uint64_t _address;
  NSString *_name, *_identifier, *_unit;
  AUValue _value, _minimum, _maximum;
}
- (uint64_t) address;
- (NSString *) displayName;
- (NSString *) identifier;
- (AUValue) value;
- (AUValue) minValue;
- (AUValue) maxValue;
- (NSString *) unitName;
- (void) setValue: (AUValue)value;
- (void) setValue: (AUValue)value originator: (id)originator;
@end

@interface AUParameterTree : NSObject
{
  NSMutableArray *_parameters;
}
- (NSArray *) allParameters;
- (AUParameter *) parameterWithAddress: (uint64_t)address;
@end

@interface AUAudioUnit : NSObject
{
  AUParameterTree *_tree;
  AUScheduleMIDIEventBlock _schedule;
}
- (NSDictionary *) fullState;
- (void) setFullState: (NSDictionary *)state;
- (AUParameterTree *) parameterTree;
- (AUScheduleMIDIEventBlock) scheduleMIDIEventBlock;
/** Built-in units have no custom view. Calls the handler with nil. */
- (void) requestViewControllerWithCompletionHandler: (GSAVUnitViewCompletion)completionHandler;
@end

@interface AVAudioUnit : AVAudioNode
{
  AUAudioUnit *_unit;
}
/** Creates a built-in component in-process and invokes the handler inline. */
+ (void) instantiateWithComponentDescription: (AudioComponentDescription)description
                                     options: (NSUInteger)options
                           completionHandler: (GSAVUnitCompletion)completionHandler;
- (AUAudioUnit *) AUAudioUnit;
@end

/** Built-in polyphonic sine instrument supporting note on/off and all notes off. */
@interface AVAudioUnitMIDIInstrument : AVAudioUnit
{
  id _synth;
}
- (void) sendMIDIEvent: (UInt8)midiStatus data1: (UInt8)data1 data2: (UInt8)data2;
/** GNUstep instruments have no native AudioToolbox handle. */
- (void *) audioUnit;
@end

@interface AVAudioUnitEffect : AVAudioUnit
- (BOOL) bypass;
- (void) setBypass: (BOOL)bypass;
@end

typedef enum
{
  AVAudioUnitEQFilterTypeParametric = 0,
  AVAudioUnitEQFilterTypeLowPass = 1,
  AVAudioUnitEQFilterTypeHighPass = 2,
  AVAudioUnitEQFilterTypeResonantLowPass = 3,
  AVAudioUnitEQFilterTypeResonantHighPass = 4,
  AVAudioUnitEQFilterTypeBandPass = 5,
  AVAudioUnitEQFilterTypeBandStop = 6,
  AVAudioUnitEQFilterTypeLowShelf = 7,
  AVAudioUnitEQFilterTypeHighShelf = 8,
  AVAudioUnitEQFilterTypeResonantLowShelf = 9,
  AVAudioUnitEQFilterTypeResonantHighShelf = 10
} AVAudioUnitEQFilterType;

@interface AVAudioUnitEQFilterParameters : NSObject
{
  AUParameter *_type, *_frequency, *_gain, *_bandwidth, *_bypass;
  double *_history;
}
- (AVAudioUnitEQFilterType) filterType;
- (void) setFilterType: (AVAudioUnitEQFilterType)filterType;
- (float) frequency;
- (void) setFrequency: (float)frequency;
- (float) bandwidth;
- (void) setBandwidth: (float)bandwidth;
- (float) gain;
- (void) setGain: (float)gain;
- (BOOL) bypass;
- (void) setBypass: (BOOL)bypass;
@end

@interface AVAudioUnitEQ : AVAudioUnitEffect
{
  NSArray *_bands;
}
/** Bands start bypassed. Frequency is in Hz, bandwidth in octaves and gain in dB. */
- (id) initWithNumberOfBands: (NSUInteger)numberOfBands;
- (NSArray *) bands;
- (float) globalGain;
- (void) setGlobalGain: (float)globalGain;
@end

@interface AVAudioUnitDelay : AVAudioUnitEffect
{
  float *_line, *_filtered;
  UInt32 _capacity, _cursor;
}
/** Delay in seconds, feedback and wet mix in percent. */
- (NSTimeInterval) delayTime;
- (void) setDelayTime: (NSTimeInterval)delayTime;
- (float) feedback;
- (void) setFeedback: (float)feedback;
- (float) lowPassCutoff;
- (void) setLowPassCutoff: (float)frequency;
- (float) wetDryMix;
- (void) setWetDryMix: (float)wetDryMix;
@end

typedef enum
{
  AVAudioUnitReverbPresetSmallRoom = 0,
  AVAudioUnitReverbPresetMediumRoom,
  AVAudioUnitReverbPresetLargeRoom,
  AVAudioUnitReverbPresetMediumHall,
  AVAudioUnitReverbPresetLargeHall,
  AVAudioUnitReverbPresetPlate,
  AVAudioUnitReverbPresetMediumChamber,
  AVAudioUnitReverbPresetLargeChamber,
  AVAudioUnitReverbPresetCathedral,
  AVAudioUnitReverbPresetLargeRoom2,
  AVAudioUnitReverbPresetMediumHall2,
  AVAudioUnitReverbPresetMediumHall3,
  AVAudioUnitReverbPresetLargeHall2
} AVAudioUnitReverbPreset;

@interface AVAudioUnitReverb : AVAudioUnitEffect
{
  float *_lines;
  UInt32 _capacity, _cursor;
}
/** Presets select GNUstep room size and decay characteristics. */
- (void) loadFactoryPreset: (AVAudioUnitReverbPreset)preset;
- (float) wetDryMix;
- (void) setWetDryMix: (float)wetDryMix;
@end

@interface AVAudioUnitComponent : NSObject
{
  NSUInteger _index;
}
- (AudioComponentDescription) audioComponentDescription;
- (NSString *) name;
- (NSString *) manufacturerName;
- (NSDictionary *) configurationDictionary;
- (BOOL) hasCustomView;
- (BOOL) isSandboxSafe;
- (BOOL) passesAUVal;
- (NSString *) versionString;
@end

@interface AVAudioUnitComponentManager : NSObject
+ (AVAudioUnitComponentManager *) sharedAudioUnitComponentManager;
/** Enumerates the built-in GNUstep audio units. Nil selects all components. */
- (NSArray *) componentsPassingTest: (GSAVComponentTest)testHandler;
- (NSArray *) componentsMatchingDescription: (AudioComponentDescription)description;
@end
#endif
#endif
