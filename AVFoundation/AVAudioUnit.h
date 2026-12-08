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
typedef id AUScheduleMIDIEventBlock;

@interface AUParameter : NSObject

/**
 * Returns the parameter address. This placeholder implementation returns
 * zero.
 */
- (uint64_t) address;

/**
 * Returns the parameter display name. This placeholder implementation
 * returns nil.
 */
- (NSString *) displayName;

/**
 * Returns the parameter identifier. This placeholder implementation returns
 * nil.
 */
- (NSString *) identifier;

/**
 * Returns the parameter value. This placeholder implementation returns
 * zero.
 */
- (AUValue) value;

/**
 * Returns the minimum parameter value. This placeholder implementation
 * returns zero.
 */
- (AUValue) minValue;

/**
 * Returns the maximum parameter value. This placeholder implementation
 * returns zero.
 */
- (AUValue) maxValue;

/**
 * Returns the parameter unit name. This placeholder implementation returns
 * nil.
 */
- (NSString *) unitName;

/**
 * Requests a parameter value change attributed to <var>originator</var>.
 * Currently ignores both arguments.
 */
- (void) setValue: (AUValue)value
       originator: (id)originator;

@end

@interface AUParameterTree : NSObject

/**
 * Returns the parameters in the tree. This placeholder implementation
 * returns an empty array.
 */
- (NSArray *) allParameters;

/**
 * Looks up a parameter by <var>address</var>. This placeholder
 * implementation returns nil.
 */
- (AUParameter *) parameterWithAddress: (uint64_t)address;

@end

@interface AUAudioUnit : NSObject

/**
 * Returns the audio unit state. This placeholder implementation returns an
 * empty dictionary.
 */
- (NSDictionary *) fullState;

/**
 * Requests restoration of <var>state</var>. This placeholder implementation
 * has no effect.
 */
- (void) setFullState: (NSDictionary *)state;

/**
 * Returns an autoreleased, empty parameter tree.
 */
- (AUParameterTree *) parameterTree;

/**
 * Returns nil because MIDI event scheduling is not implemented.
 */
- (AUScheduleMIDIEventBlock) scheduleMIDIEventBlock;

/**
 * Requests an audio unit view controller. This placeholder implementation
 * does nothing and does not invoke <var>completionHandler</var>.
 */
- (void) requestViewControllerWithCompletionHandler: (id)completionHandler;

@end

@interface AVAudioUnit : AVAudioNode

/**
 * Requests creation of an audio unit for the supplied component description
 * and options. This placeholder implementation does nothing and does not
 * invoke <var>completionHandler</var>.
 */
+ (void) instantiateWithComponentDescription: (AudioComponentDescription)audioComponentDescription
                                     options: (NSUInteger)options
                           completionHandler: (id)completionHandler;

/**
 * Returns an autoreleased placeholder AUAudioUnit object.
 */
- (AUAudioUnit *) AUAudioUnit;

@end

@interface AVAudioUnitMIDIInstrument : AVAudioUnit

/**
 * Requests delivery of a MIDI status byte and two data bytes. This
 * placeholder implementation has no effect.
 */
- (void) sendMIDIEvent: (UInt8)midiStatus
                 data1: (UInt8)data1
                 data2: (UInt8)data2;

/**
 * Returns NULL because no native audio unit is available.
 */
- (void *) audioUnit;

@end

@interface AVAudioUnitEffect : AVAudioUnit
{
  BOOL _bypass;
}

/**
 * Returns the stored effect bypass flag.
 */
- (BOOL) bypass;

/**
 * Sets the effect bypass flag to <var>bypass</var>.
 */
- (void) setBypass: (BOOL)bypass;

@end

typedef enum
{
  AVAudioUnitEQFilterTypeLowPass = 1
} AVAudioUnitEQFilterType;

@interface AVAudioUnitEQFilterParameters : NSObject

/**
 * Requests the EQ <var>filterType</var>. This placeholder implementation
 * has no effect.
 */
- (void) setFilterType: (AVAudioUnitEQFilterType)filterType;

/**
 * Requests an EQ frequency in hertz. This placeholder implementation has no
 * effect.
 */
- (void) setFrequency: (float)frequency;

/**
 * Requests EQ band bypass. This placeholder implementation has no effect.
 */
- (void) setBypass: (BOOL)bypass;

@end

@interface AVAudioUnitEQ : AVAudioUnitEffect
{
  NSMutableArray *_bands;
  float _globalGain;
}

/**
 * Initializes an equalizer containing <var>numberOfBands</var> placeholder
 * band parameter objects.
 */
- (id) initWithNumberOfBands: (NSUInteger)numberOfBands;

/**
 * Returns the equalizer's band parameter objects.
 */
- (NSArray *) bands;

/**
 * Stores <var>globalGain</var> as the equalizer gain in decibels. Audio
 * processing is not implemented.
 */
- (void) setGlobalGain: (float)globalGain;

@end

@interface AVAudioUnitDelay : AVAudioUnitEffect

/**
 * Requests a delay of <var>delayTime</var> seconds. This placeholder
 * implementation has no effect.
 */
- (void) setDelayTime: (NSTimeInterval)delayTime;

/**
 * Requests the delay feedback percentage. This placeholder implementation
 * has no effect.
 */
- (void) setFeedback: (float)feedback;

/**
 * Requests the wet signal percentage. This placeholder implementation has
 * no effect.
 */
- (void) setWetDryMix: (float)wetDryMix;

@end

typedef enum
{
  AVAudioUnitReverbPresetMediumHall = 5
} AVAudioUnitReverbPreset;

@interface AVAudioUnitReverb : AVAudioUnitEffect

/**
 * Requests reverb <var>preset</var>. This placeholder implementation has no
 * effect.
 */
- (void) loadFactoryPreset: (AVAudioUnitReverbPreset)preset;

/**
 * Requests the wet signal percentage. This placeholder implementation has
 * no effect.
 */
- (void) setWetDryMix: (float)wetDryMix;

@end

@interface AVAudioUnitComponent : NSObject

/**
 * Returns a component description with all fields set to zero.
 */
- (AudioComponentDescription) audioComponentDescription;

/**
 * Returns the audio component name. This placeholder implementation returns
 * nil.
 */
- (NSString *) name;

/**
 * Returns the component manufacturer. This placeholder implementation
 * returns nil.
 */
- (NSString *) manufacturerName;

/**
 * Returns the component configuration. This placeholder implementation
 * returns an empty dictionary.
 */
- (NSDictionary *) configurationDictionary;

/**
 * Returns NO because no custom audio component view is available.
 */
- (BOOL) hasCustomView;

/**
 * Returns YES as a placeholder value; no component sandbox validation is
 * performed.
 */
- (BOOL) isSandboxSafe;

/**
 * Returns YES as a placeholder value; no audio unit validation is
 * performed.
 */
- (BOOL) passesAUVal;

/**
 * Returns the component version. This placeholder implementation returns
 * nil.
 */
- (NSString *) versionString;

@end

@interface AVAudioUnitComponentManager : NSObject

/**
 * Returns the shared audio unit component manager.
 */
+ (AVAudioUnitComponentManager *) sharedAudioUnitComponentManager;

/**
 * Returns an empty array because component discovery is not implemented.
 * Does not invoke <var>testHandler</var>.
 */
- (NSArray *) componentsPassingTest: (id)testHandler;

@end

#endif

#endif
