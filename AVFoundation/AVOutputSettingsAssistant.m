/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVOutputSettingsAssistant.h>
#import <AVFoundation/GSAVMediaSettings.h>
#import <AVFoundation/AVAudioTypes.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)
NSString *const AVOutputSettingsPreset640x480 = @"AVOutputSettingsPreset640x480";
NSString *const AVOutputSettingsPreset960x540 = @"AVOutputSettingsPreset960x540";
NSString *const AVOutputSettingsPreset1280x720
  = @"AVOutputSettingsPreset1280x720";
NSString *const AVOutputSettingsPreset1920x1080
  = @"AVOutputSettingsPreset1920x1080";
NSString *const AVOutputSettingsPreset3840x2160
  = @"AVOutputSettingsPreset3840x2160";

@implementation AVOutputSettingsAssistant
@synthesize preset = _preset;

+ (NSArray *) availableOutputSettingsPresets
{
  return [NSArray arrayWithObjects: AVOutputSettingsPreset640x480,
                                   AVOutputSettingsPreset960x540,
                                   AVOutputSettingsPreset1280x720,
                                   AVOutputSettingsPreset1920x1080,
                                   AVOutputSettingsPreset3840x2160, nil];
}

+ (id) outputSettingsAssistantWithPreset: (NSString *)preset
{
  if (![[self availableOutputSettingsPresets] containsObject: preset])
    return nil;
  AVOutputSettingsAssistant *a = AUTORELEASE([self new]);
  a->_preset = [preset copy];
  return a;
}

- (NSString *) outputFileType
{
  return AVFileTypeMPEG4;
}

- (NSDictionary *) videoSettings
{
  if (!_preset)
    return nil;
  NSArray *dims = [[_preset substringFromIndex: [@"AVOutputSettingsPreset" length]]
    componentsSeparatedByString: @"x"];
  return [NSDictionary
    dictionaryWithObjectsAndKeys: AVVideoCodecTypeH264, AVVideoCodecKey,
                                 [NSNumber
                                   numberWithInt: [[dims firstObject] intValue]],
                                 AVVideoWidthKey,
                                 [NSNumber
                                   numberWithInt: [[dims lastObject] intValue]],
                                 AVVideoHeightKey, nil];
}

- (NSDictionary *) audioSettings
{
  return [NSDictionary dictionaryWithObjectsAndKeys: @"aac", GSAVAudioCodecKey,
                                                    @48000, AVSampleRateKey, @2,
                                                    AVNumberOfChannelsKey, nil];
}

- (void) dealloc
{
  RELEASE(_preset);
  DEALLOC
}

@end
#endif
