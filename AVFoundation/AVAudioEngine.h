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

/**
 * Returns the number of input buses. The base node currently returns zero.
 */
- (NSUInteger) numberOfInputs;

/**
 * Returns the number of output buses. The base node currently returns zero.
 */
- (NSUInteger) numberOfOutputs;

/**
 * Returns the format for input <var>bus</var>. The base node currently
 * returns nil.
 */
- (AVAudioFormat *) inputFormatForBus: (NSUInteger)bus;

/**
 * Returns the format for output <var>bus</var>. The base node currently
 * returns nil.
 */
- (AVAudioFormat *) outputFormatForBus: (NSUInteger)bus;

/**
 * Returns the name of input <var>bus</var>. The base node currently returns
 * nil.
 */
- (NSString *) nameForInputBus: (NSUInteger)bus;

/**
 * Returns the name of output <var>bus</var>. The base node currently
 * returns nil.
 */
- (NSString *) nameForOutputBus: (NSUInteger)bus;

/**
 * Resets node processing state. The disconnected base node has no state to
 * reset.
 */
- (void) reset;

@end

@interface AVAudioSourceNode : AVAudioNode
{
  AVAudioFormat *_format;
  AVAudioSourceNodeRenderBlock _renderBlock;
}

/**
 * Initializes a source node retaining <var>format</var> and copying render
 * <var>block</var>. The current engine does not invoke the block.
 */
- (id) initWithFormat: (AVAudioFormat *)format
          renderBlock: (AVAudioSourceNodeRenderBlock)block;

@end

@interface AVAudioEngine : NSObject
{
  AVAudioNode *_mainMixerNode;
  BOOL _running;
}

/**
 * Requests attachment of <var>node</var> to the engine. Currently has no
 * effect because audio graph processing is not implemented.
 */
- (void) attachNode: (AVAudioNode *)node;

/**
 * Requests a connection from <var>node1</var> to <var>node2</var> using
 * <var>format</var>. Currently has no effect because audio graph processing
 * is not implemented.
 */
- (void) connect: (AVAudioNode *)node1
              to: (AVAudioNode *)node2
          format: (AVAudioFormat *)format;

/**
 * Marks the engine as running and returns YES. Currently performs no audio
 * processing and does not modify <var>outError</var>.
 */
- (BOOL) startAndReturnError: (NSError **)outError;

/**
 * Clears the engine running flag. No audio graph processing is currently
 * implemented.
 */
- (void) stop;

/**
 * Returns YES if the engine has been marked as running.
 */
- (BOOL) isRunning;

/**
 * Returns the engine's placeholder mixer node.
 */
- (AVAudioNode *) mainMixerNode;

@end

#endif

#endif
