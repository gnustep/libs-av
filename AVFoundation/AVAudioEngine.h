/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVAudioEngine_h_GNUSTEP_INCLUDE
#define _AVAudioEngine_h_GNUSTEP_INCLUDE

#import <Foundation/NSObject.h>
#import <Foundation/NSNotification.h>
#import <AVFoundation/AVAudioTypes.h>
#import <AVFoundation/AVAudioFormat.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

extern NSString * const AVAudioEngineConfigurationChangeNotification;

@class AVAudioNode;
typedef id AVAudioSourceNodeRenderBlock;

@interface AVAudioNode : NSObject

- (NSUInteger) numberOfInputs;
- (NSUInteger) numberOfOutputs;
- (AVAudioFormat *) inputFormatForBus: (NSUInteger)bus;
- (AVAudioFormat *) outputFormatForBus: (NSUInteger)bus;
- (NSString *) nameForInputBus: (NSUInteger)bus;
- (NSString *) nameForOutputBus: (NSUInteger)bus;
- (void) reset;

@end

@interface AVAudioSourceNode : AVAudioNode
{
  AVAudioFormat *_format;
  AVAudioSourceNodeRenderBlock _renderBlock;
}

- (id) initWithFormat: (AVAudioFormat *)format
          renderBlock: (AVAudioSourceNodeRenderBlock)block;

@end

@interface AVAudioEngine : NSObject
{
  AVAudioNode *_mainMixerNode;
  BOOL _running;
}

- (void) attachNode: (AVAudioNode *)node;
- (void) connect: (AVAudioNode *)node1
              to: (AVAudioNode *)node2
          format: (AVAudioFormat *)format;
- (BOOL) startAndReturnError: (NSError **)outError;
- (void) stop;
- (BOOL) isRunning;
- (AVAudioNode *) mainMixerNode;

@end

#endif

#endif
