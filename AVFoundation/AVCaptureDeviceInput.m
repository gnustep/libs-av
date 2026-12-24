/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVCaptureDeviceInput.h>
#import <Foundation/Foundation.h>
#import "AVBackendPrivate.h"

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

#import "AVCaptureDevice.h"
#import "AVCaptureInputPort.h"
#import "AVAudioApplication.h"
#import "AVMediaFormat.h"
#import "GSAVSampleBuffer.h"
#ifdef AVFOUNDATION_HAVE_SDL
#include <SDL.h>
#endif
@implementation AVCaptureDeviceInput

+ (id) deviceInputWithDevice: (id)device error: (NSError **)error
{
  return AUTORELEASE([[self alloc] initWithDevice: device error: error]);
}

- (id) initWithDevice: (id)device error: (NSError **)error
{
  if (error)
    *error = nil;
  if ((self = [super init]))
    {
      if (![device isKindOfClass: [AVCaptureDevice class]]
          || ![device hasMediaType: AVMediaTypeAudio])
        {
          if (error)
            *error = AVUnsupportedBackendError(@"Device input");
          RELEASE(self);
          return nil;
        }
      ASSIGN(_device, device);
      AVCaptureInputPort *port = AUTORELEASE(
        [[AVCaptureInputPort alloc] initWithMediaType: AVMediaTypeAudio]);
      ASSIGN(_ports, [NSArray arrayWithObject: port]);
    }
  return self;
}

- (AVCaptureDevice *) device
{
  return _device;
}

- (BOOL) _startCapture
{
#if defined(AVFOUNDATION_HAVE_SDL) && defined(AVFOUNDATION_HAVE_FFMPEG_MEDIA)
  if (!_device || _captureID || SDL_InitSubSystem(SDL_INIT_AUDIO) != 0)
    return NO;
  SDL_AudioSpec spec = { 0 };
  spec.freq = 48000;
  spec.channels = 1;
  spec.format = AUDIO_F32SYS;
  spec.samples = 512;
  _captureID = SDL_OpenAudioDevice([[_device localizedName] UTF8String], 1, &spec,
                                   NULL, 0);
  if (!_captureID)
    {
      SDL_QuitSubSystem(SDL_INIT_AUDIO);
      return NO;
    }
  _frames = 0;
  SDL_PauseAudioDevice(_captureID, 0);
  return YES;
#else
  return NO;
#endif
}

- (GSAVSampleBuffer *) _copyAudioSample
{
#ifdef AVFOUNDATION_HAVE_SDL
  float pcm[4800];
  if (!_captureID)
    return nil;
  unsigned int bytes = SDL_DequeueAudio(_captureID, pcm, sizeof(pcm));
  if (!bytes)
    return nil;
  if ([[AVAudioApplication sharedInstance] isInputMuted])
    memset(pcm, 0, bytes);
  CMTime time = _frames <= INT_MAX ? CMTimeMake((int)_frames, 48000)
    : CMTimeMakeWithSeconds(_frames / 48000.0, 600);
  _frames += bytes / sizeof(float);
  return RETAIN([GSAVSampleBuffer
    sampleBufferWithFloatAudioData: [NSData dataWithBytes: pcm length: bytes]
                        sampleRate: 48000
                          channels: 1
                  presentationTime: time]);
#else
  return nil;
#endif
}

- (void) _stopCapture
{
#ifdef AVFOUNDATION_HAVE_SDL
  if (_captureID)
    {
      SDL_CloseAudioDevice(_captureID);
      SDL_QuitSubSystem(SDL_INIT_AUDIO);
      _captureID = 0;
    }
#endif
}

- (void) dealloc
{
  [self _stopCapture];
  RELEASE(_device);
  DEALLOC
}
@end

#endif
