/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import "GSAVAudioGraphPrivate.h"
#import <AVFoundation/AVError.h>
#include <math.h>
#ifdef AVFOUNDATION_HAVE_SDL
#include <SDL.h>
#endif

NSString * const AVAudioEngineConfigurationChangeNotification =
  @"AVAudioEngineConfigurationChangeNotification";

static BOOL
fail(NSError **error, NSString *message)
{
  if (error)
    *error = [NSError errorWithDomain: AVFoundationErrorDomain code: AVErrorUnknown
      userInfo: [NSDictionary dictionaryWithObject: message
        forKey: NSLocalizedDescriptionKey]];
  return NO;
}

static BOOL
validFormat(AVAudioFormat *format)
{
  double rate = [format sampleRate];
  return rate >= 1 && rate <= 384000 && floor(rate) == rate
    && [format channelCount] > 0 && [format channelCount] <= 32;
}

static BOOL
matches(AVAudioFormat *a, AVAudioFormat *b)
{
  return [a sampleRate] == [b sampleRate] && [a channelCount] == [b channelCount];
}

@implementation AVAudioNode

- (id) init
{
  if ((self = [super init])) _inputs = [NSMutableArray new];
  return self;
}

- (AVAudioEngine *) engine { return _engine; }
- (NSUInteger) numberOfInputs { return [_inputs count]; }
- (NSUInteger) numberOfOutputs { return _destination || [self _isSource] ? 1 : 0; }

- (AVAudioFormat *) inputFormatForBus: (NSUInteger)bus
{
  return bus < [_inputs count] ? [[_inputs objectAtIndex: bus] outputFormatForBus: 0] : nil;
}

- (AVAudioFormat *) outputFormatForBus: (NSUInteger)bus
{
  if (bus || ![self numberOfOutputs]) return nil;
  if (_connectionFormat) return _connectionFormat;
  if ([self _sourceFormat]) return [self _sourceFormat];
  if (_scratch) return [_scratch format];
  return [self inputFormatForBus: 0];
}

- (NSString *) nameForInputBus: (NSUInteger)bus
{
  return bus < [self numberOfInputs]
    ? [NSString stringWithFormat: @"Input %lu", (unsigned long)bus] : nil;
}

- (NSString *) nameForOutputBus: (NSUInteger)bus
{
  return bus < [self numberOfOutputs] ? @"Output" : nil;
}

- (void) reset
{
  [_scratch setFrameLength: 0];
}

- (BOOL) _isSource { return NO; }
- (AVAudioFormat *) _sourceFormat { return nil; }
- (BOOL) _prepareProcessing: (AVAudioFormat *)format { return YES; }
- (void) _releaseProcessing
{
  DESTROY(_scratch);
}
- (OSStatus) _process: (AVAudioPCMBuffer *)buffer atTime: (const AudioTimeStamp *)time
{
  return noErr;
}

- (void) dealloc
{
  RELEASE(_inputs);
  RELEASE(_scratch);
  RELEASE(_connectionFormat);
  DEALLOC
}
@end

@implementation AVAudioSourceNode
- (id) initWithRenderBlock: (AVAudioSourceNodeRenderBlock)block
{
  return [self initWithFormat: nil renderBlock: block];
}

- (id) initWithFormat: (AVAudioFormat *)format
          renderBlock: (AVAudioSourceNodeRenderBlock)block
{
  if ((self = [super init]))
    {
      if (!block || (format && !validFormat(format))) { RELEASE(self); return nil; }
      _format = RETAIN(format);
      _renderBlock = Block_copy(block);
    }
  return self;
}

- (BOOL) _isSource { return YES; }
- (AVAudioFormat *) _sourceFormat { return _format; }

- (BOOL) _prepareProcessing: (AVAudioFormat *)format
{
  _buffers = calloc(1, sizeof(AudioBufferList)
    + ([format channelCount] - 1) * sizeof(AudioBuffer));
  return _buffers && _renderBlock;
}

- (OSStatus) _process: (AVAudioPCMBuffer *)buffer atTime: (const AudioTimeStamp *)time
{
  BOOL silent = NO;
  UInt32 channels = [[buffer format] channelCount], c;
  UInt32 bytes = [buffer frameLength] * sizeof(float);
  float **data = [buffer floatChannelData];
  OSStatus result;

  _buffers->mNumberBuffers = channels;
  for (c = 0; c < channels; c++)
    {
      AudioBuffer *b = &_buffers->mBuffers[c];
      b->mData = data[c];
      b->mDataByteSize = bytes;
      b->mNumberChannels = 1;
    }
  result = CALL_NON_NULL_BLOCK(_renderBlock, &silent, time, [buffer frameLength], _buffers);
  if (silent)
    for (c = 0; c < channels; c++) memset(data[c], 0, bytes);
  return result;
}

- (void) _releaseProcessing
{
  free(_buffers);
  _buffers = NULL;
  [super _releaseProcessing];
}

- (void) dealloc
{
  if (_renderBlock) Block_release(_renderBlock);
  RELEASE(_format);
  DEALLOC
}
@end

@implementation AVAudioMixerNode
- (id) init
{
  if ((self = [super init])) _outputVolume = 1;
  return self;
}
- (NSUInteger) numberOfOutputs { return 1; }
- (float) outputVolume
{
  float volume;
  __atomic_load(&_outputVolume, &volume, __ATOMIC_RELAXED);
  return volume;
}
- (void) setOutputVolume: (float)value
{
  value = fminf(1, fmaxf(0, value));
  __atomic_store(&_outputVolume, &value, __ATOMIC_RELAXED);
}

- (OSStatus) _process: (AVAudioPCMBuffer *)buffer atTime: (const AudioTimeStamp *)time
{
  float gain = [self outputVolume];
  UInt32 c, i, frames = [buffer frameLength];
  float **data = [buffer floatChannelData];
  if (gain != 1)
    for (c = 0; c < [[buffer format] channelCount]; c++)
      for (i = 0; i < frames; i++) data[c][i] *= gain;
  return noErr;
}
@end

/* A single output per node makes the reachable graph a tree. Allocate its
 * scratch space once, then pull each source exactly once per render cycle. */
static OSStatus
renderNode(AVAudioNode *node, AVAudioFrameCount frames, const AudioTimeStamp *time)
{
  AVAudioPCMBuffer *buffer = node->_scratch;
  UInt32 c, i, channels = [[buffer format] channelCount];
  float **data = [buffer floatChannelData];
  AVAudioNode *input;

  [buffer setFrameLength: frames];
  for (c = 0; c < channels; c++) memset(data[c], 0, frames * sizeof(float));
  for (input in node->_inputs)
    {
      OSStatus status = renderNode(input, frames, time);
      float **source = [input->_scratch floatChannelData];
      if (status) return status;
      for (c = 0; c < channels; c++)
        for (i = 0; i < frames; i++) data[c][i] += source[c][i];
    }
  return [node _process: buffer atTime: time];
}

@interface AVAudioEngine (Device)
- (void) _fillStream: (float *)stream bytes: (int)length;
@end

#ifdef AVFOUNDATION_HAVE_SDL
static void
audioCallback(void *context, Uint8 *stream, int length)
{
  CREATE_AUTORELEASE_POOL(pool);
  [(AVAudioEngine *)context _fillStream: (float *)stream bytes: length];
  RELEASE(pool);
}
#endif

@implementation AVAudioEngine

- (id) init
{
  if ((self = [super init]))
    {
      _nodes = [NSMutableSet new];
      _mainMixerNode = [AVAudioMixerNode new];
      [self attachNode: _mainMixerNode];
    }
  return self;
}

- (AVAudioMixerNode *) mainMixerNode { return _mainMixerNode; }
- (NSSet *) attachedNodes { return AUTORELEASE([_nodes copy]); }

- (void) _checkStopped
{
  if (_running || _paused || _rendering)
    [NSException raise: NSInternalInconsistencyException format: @"Stop the audio engine first"];
}

- (void) attachNode: (AVAudioNode *)node
{
  [self _checkStopped];
  if (!node || (node->_engine && node->_engine != self))
    [NSException raise: NSInvalidArgumentException format: @"Invalid audio node ownership"];
  node->_engine = self;
  [_nodes addObject: node];
}

- (void) disconnectNodeOutput: (AVAudioNode *)node
{
  [self _checkStopped];
  if (!node || node->_engine != self || !node->_destination) return;
  [node->_destination->_inputs removeObjectIdenticalTo: node];
  node->_destination = nil;
  DESTROY(node->_connectionFormat);
}

- (void) disconnectNodeInput: (AVAudioNode *)node
{
  [self _checkStopped];
  if (!node || node->_engine != self) return;
  while ([node->_inputs count]) [self disconnectNodeOutput: [node->_inputs lastObject]];
}

- (void) detachNode: (AVAudioNode *)node
{
  [self _checkStopped];
  if (!node || node->_engine != self || node == _mainMixerNode) return;
  [self disconnectNodeInput: node];
  [self disconnectNodeOutput: node];
  node->_engine = nil;
  [_nodes removeObject: node];
}

- (void) connect: (AVAudioNode *)from to: (AVAudioNode *)to format: (AVAudioFormat *)format
{
  AVAudioNode *cursor;
  [self _checkStopped];
  if (!from || !to || from->_engine != self || to->_engine != self
      || from == _mainMixerNode || [to _isSource] || (format && !validFormat(format)))
    [NSException raise: NSInvalidArgumentException format: @"Invalid audio connection"];
  for (cursor = to; cursor; cursor = cursor->_destination)
    if (cursor == from)
      [NSException raise: NSInvalidArgumentException format: @"Audio graph cycle"];
  [self disconnectNodeOutput: from];
  if (![to isKindOfClass: [AVAudioMixerNode class]]) [self disconnectNodeInput: to];
  [to->_inputs addObject: from];
  from->_destination = to;
  ASSIGN(from->_connectionFormat, format);
}

- (BOOL) enableManualRenderingMode: (AVAudioEngineManualRenderingMode)mode
                           format: (AVAudioFormat *)format
                maximumFrameCount: (AVAudioFrameCount)count error: (NSError **)error
{
  if (error) *error = nil;
  if (_running || _paused || _rendering || mode != AVAudioEngineManualRenderingModeOffline
      || !validFormat(format) || !count || count > UINT32_MAX / sizeof(float))
    return fail(error, @"Offline rendering requires a stopped engine and valid format and frame limit");
  ASSIGN(_manualFormat, format);
  _maximumFrames = count;
  _sampleTime = 0;
  return YES;
}

- (void) disableManualRenderingMode
{
  [self _checkStopped];
  DESTROY(_manualFormat);
  _maximumFrames = 0;
  _sampleTime = 0;
}

- (BOOL) isInManualRenderingMode { return _manualFormat != nil; }
- (AVAudioFormat *) manualRenderingFormat { return _manualFormat; }
- (AVAudioFrameCount) manualRenderingMaximumFrameCount { return _maximumFrames; }
- (AVAudioFramePosition) manualRenderingSampleTime { return _manualFormat ? _sampleTime : 0; }

- (void) _releaseResources
{
  AVAudioNode *node;
  for (node in _nodes) [node _releaseProcessing];
}

- (BOOL) startAndReturnError: (NSError **)error
{
  AVAudioNode *node;
  AVAudioFormat *format = _manualFormat;
  NSMutableArray *order;
  NSUInteger i;
  BOOL hasSource = NO;
  UInt32 capacity = _manualFormat ? _maximumFrames : 512;

  if (error) *error = nil;
  if (_running || _paused)
    {
      if ([self lastRenderStatus]) return fail(error, @"Stop the failed engine before restarting");
      _running = YES;
      _paused = NO;
#ifdef AVFOUNDATION_HAVE_SDL
      if (_device) SDL_PauseAudioDevice(_device, 0);
#endif
      return YES;
    }
  order = [NSMutableArray arrayWithObject: _mainMixerNode];
  for (i = 0; i < [order count]; i++)
    {
      AVAudioFormat *source;
      node = [order objectAtIndex: i];
      [order addObjectsFromArray: node->_inputs];
      source = [node _sourceFormat];
      if ([node _isSource]) hasSource = YES;
      if (!format) format = source ? source : node->_connectionFormat;
      if ((source && !matches(format, source)) ||
          (node->_connectionFormat && !matches(format, node->_connectionFormat)))
        return fail(error, @"All nodes must use the same PCM sample rate and channel count");
    }
  if (!hasSource) return fail(error, @"Connect a source to the main mixer before starting");
  if (!format) format = AUTORELEASE([[AVAudioFormat alloc]
    initStandardFormatWithSampleRate: 48000 channels: 2]);
  for (node in order)
    {
      node->_scratch = [[AVAudioPCMBuffer alloc] initWithPCMFormat: format frameCapacity: capacity];
      if (!node->_scratch || ![node _prepareProcessing: format])
        {
          [self _releaseResources];
          return fail(error, @"Cannot prepare audio node or allocate processing buffers");
        }
    }
  __atomic_store_n(&_renderStatus, 0, __ATOMIC_RELEASE);
  if (!_manualFormat)
    {
#ifdef AVFOUNDATION_HAVE_SDL
      SDL_AudioSpec spec;
      SDL_zero(spec);
      spec.freq = [format sampleRate];
      spec.channels = [format channelCount];
      spec.format = AUDIO_F32SYS;
      spec.samples = capacity;
      spec.userdata = self;
      spec.callback = audioCallback;
      if (SDL_InitSubSystem(SDL_INIT_AUDIO))
        {
          [self _releaseResources];
          return fail(error, [NSString stringWithUTF8String: SDL_GetError()]);
        }
      _device = SDL_OpenAudioDevice(NULL, 0, &spec, NULL, 0);
      if (!_device)
        {
          fail(error, [NSString stringWithUTF8String: SDL_GetError()]);
          [self _releaseResources];
          SDL_QuitSubSystem(SDL_INIT_AUDIO);
          return NO;
        }
      SDL_PauseAudioDevice(_device, 0);
#else
      [self _releaseResources];
      return fail(error, @"Live audio requires SDL2");
#endif
    }
  _running = YES;
  return YES;
}

- (OSStatus) lastRenderStatus
{
  return __atomic_load_n(&_renderStatus, __ATOMIC_ACQUIRE);
}

- (BOOL) isRunning { return _running && ![self lastRenderStatus]; }

- (OSStatus) _renderFrames: (UInt32)frames
{
  AudioTimeStamp time = { _sampleTime, kAudioTimeStampSampleTimeValid };
  OSStatus status = renderNode(_mainMixerNode, frames, &time);
  if (!status) _sampleTime += frames;
  return status;
}

- (void) _fillStream: (float *)stream bytes: (int)length
{
  AVAudioPCMBuffer *buffer = _mainMixerNode->_scratch;
  UInt32 channels = [[buffer format] channelCount];
  UInt32 frames = length / (channels * sizeof(float)), c, i;
  float **data = [buffer floatChannelData];
  OSStatus status = [self lastRenderStatus];
  if (!status)
    status = frames > [buffer frameCapacity] ? -1 : [self _renderFrames: frames];
  if (status)
    {
      __atomic_store_n(&_renderStatus, status, __ATOMIC_RELEASE);
      memset(stream, 0, length);
      return;
    }
  for (i = 0; i < frames; i++)
    for (c = 0; c < channels; c++) *stream++ = data[c][i];
}

- (AVAudioEngineManualRenderingStatus) renderOffline: (AVAudioFrameCount)frames
    toBuffer: (AVAudioPCMBuffer *)buffer error: (NSError **)error
{
  UInt32 c;
  OSStatus status;
  if (error) *error = nil;
  if (_rendering) return AVAudioEngineManualRenderingStatusCannotDoInCurrentContext;
  [buffer setFrameLength: 0];
  if (!_manualFormat || !_running || !frames || frames > _maximumFrames
      || frames > [buffer frameCapacity] || !matches([buffer format], _manualFormat))
    {
      fail(error, @"Start offline rendering and supply a matching buffer and valid frame count");
      return AVAudioEngineManualRenderingStatusError;
    }
  _rendering = YES;
  @try { status = [self _renderFrames: frames]; }
  @finally { _rendering = NO; }
  if (status)
    {
      fail(error, [NSString stringWithFormat: @"Audio source returned status %d", status]);
      return AVAudioEngineManualRenderingStatusError;
    }
  for (c = 0; c < [_manualFormat channelCount]; c++)
    memcpy([buffer floatChannelData][c], [_mainMixerNode->_scratch floatChannelData][c],
      frames * sizeof(float));
  [buffer setFrameLength: frames];
  return AVAudioEngineManualRenderingStatusSuccess;
}

- (void) pause
{
  if (!_running) return;
  _paused = YES;
#ifdef AVFOUNDATION_HAVE_SDL
  if (_device) SDL_PauseAudioDevice(_device, 1);
#endif
  _running = NO;
}

- (void) reset
{
  AVAudioNode *node;
#ifdef AVFOUNDATION_HAVE_SDL
  if (_device) SDL_LockAudioDevice(_device);
#endif
  _sampleTime = 0;
  for (node in _nodes) [node reset];
#ifdef AVFOUNDATION_HAVE_SDL
  if (_device) SDL_UnlockAudioDevice(_device);
#endif
}

- (void) stop
{
  if (_rendering)
    [NSException raise: NSInternalInconsistencyException format: @"Cannot stop from a render block"];
#ifdef AVFOUNDATION_HAVE_SDL
  if (_device)
    {
      SDL_CloseAudioDevice(_device);
      SDL_QuitSubSystem(SDL_INIT_AUDIO);
      _device = 0;
    }
#endif
  _running = _paused = NO;
  [self reset];
  [self _releaseResources];
}

- (void) dealloc
{
  AVAudioNode *node;
  [self stop];
  for (node in _nodes)
    {
      [self disconnectNodeOutput: node];
      node->_engine = nil;
    }
  RELEASE(_mainMixerNode);
  RELEASE(_nodes);
  RELEASE(_manualFormat);
  DEALLOC
}
@end
