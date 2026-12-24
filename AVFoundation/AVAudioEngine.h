/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVAudioEngine_h_GNUSTEP_INCLUDE
#define _AVAudioEngine_h_GNUSTEP_INCLUDE
#import <Foundation/Foundation.h>
#import <GNUstepBase/GSBlocks.h>
#import <AVFoundation/AVAudioPCMBuffer.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

extern NSString * const AVAudioEngineConfigurationChangeNotification;

@class AVAudioEngine;
DEFINE_BLOCK_TYPE(AVAudioSourceNodeRenderBlock, OSStatus, BOOL *,
  const AudioTimeStamp *, AVAudioFrameCount, AudioBufferList *);

typedef NS_ENUM(NSInteger, AVAudioEngineManualRenderingMode)
{
  AVAudioEngineManualRenderingModeOffline = 0,
  AVAudioEngineManualRenderingModeRealtime = 1
};

typedef NS_ENUM(NSInteger, AVAudioEngineManualRenderingStatus)
{
  AVAudioEngineManualRenderingStatusError = -1,
  AVAudioEngineManualRenderingStatusSuccess = 0,
  AVAudioEngineManualRenderingStatusInsufficientDataFromInputNode,
  AVAudioEngineManualRenderingStatusCannotDoInCurrentContext
};

@interface AVAudioNode : NSObject
{
@package
  AVAudioEngine *_engine;
  NSMutableArray *_inputs;
  AVAudioNode *_destination;
  AVAudioFormat *_connectionFormat;
  AVAudioPCMBuffer *_scratch;
}
- (AVAudioEngine *) engine;
- (NSUInteger) numberOfInputs;
- (NSUInteger) numberOfOutputs;
- (AVAudioFormat *) inputFormatForBus: (NSUInteger)bus;
- (AVAudioFormat *) outputFormatForBus: (NSUInteger)bus;
- (NSString *) nameForInputBus: (NSUInteger)bus;
- (NSString *) nameForOutputBus: (NSUInteger)bus;
/** Clears processing history without changing parameters. */
- (void) reset;
@end

@interface AVAudioSourceNode : AVAudioNode
{
  AVAudioFormat *_format;
  AVAudioSourceNodeRenderBlock _renderBlock;
  AudioBufferList *_buffers;
}
/** Supplies one writable float buffer per channel. Set the silence flag
 * to discard the block's output, or return a nonzero status on failure. */
- (id) initWithFormat: (AVAudioFormat *)format
          renderBlock: (AVAudioSourceNodeRenderBlock)block;
- (id) initWithRenderBlock: (AVAudioSourceNodeRenderBlock)block;
@end

@interface AVAudioMixerNode : AVAudioNode
{
  float _outputVolume;
}
- (float) outputVolume;
- (void) setOutputVolume: (float)volume;
@end

/** A graph of planar float PCM sources, effects and mixers. Use a single
 * sample rate and channel count. Configure connections while stopped.
 * Live rendering requires SDL2. Offline rendering needs no audio device.
 * Use one control thread and never change the graph from a render block. */
@interface AVAudioEngine : NSObject
{
  AVAudioMixerNode *_mainMixerNode;
  NSMutableSet *_nodes;
  AVAudioFormat *_manualFormat;
  AVAudioFrameCount _maximumFrames;
  AVAudioFramePosition _sampleTime;
  unsigned int _device;
  int _renderStatus;
  BOOL _running;
  BOOL _paused;
  BOOL _rendering;
}
- (void) attachNode: (AVAudioNode *)node;
- (void) detachNode: (AVAudioNode *)node;
- (NSSet *) attachedNodes;
/** Each node feeds one destination. Mixers sum multiple inputs. */
- (void) connect: (AVAudioNode *)node1
              to: (AVAudioNode *)node2
          format: (AVAudioFormat *)format;
- (void) disconnectNodeInput: (AVAudioNode *)node;
- (void) disconnectNodeOutput: (AVAudioNode *)node;
- (AVAudioMixerNode *) mainMixerNode;
- (BOOL) startAndReturnError: (NSError **)outError;
- (BOOL) isRunning;
/** Suspends rendering. Start again to continue from the same sample. */
- (void) pause;
/** Stops the device, resets sample time and frees graph buffers. */
- (void) stop;
- (void) reset;
/** GNUstep extension. Status from the last failed live source callback. */
- (OSStatus) lastRenderStatus;
/** Only offline manual rendering is supported. */
- (BOOL) enableManualRenderingMode: (AVAudioEngineManualRenderingMode)mode
                           format: (AVAudioFormat *)format
                maximumFrameCount: (AVAudioFrameCount)count
                            error: (NSError **)error;
- (void) disableManualRenderingMode;
- (BOOL) isInManualRenderingMode;
- (AVAudioFormat *) manualRenderingFormat;
- (AVAudioFrameCount) manualRenderingMaximumFrameCount;
- (AVAudioFramePosition) manualRenderingSampleTime;
- (AVAudioEngineManualRenderingStatus) renderOffline: (AVAudioFrameCount)frames
                                    toBuffer: (AVAudioPCMBuffer *)buffer
                                       error: (NSError **)error;
@end
#endif
#endif
