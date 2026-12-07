/* Copyright (C) 2026 Free Software Foundation, Inc.
   SPDX-License-Identifier: GPL-3.0-or-later
   Author: Gregory Casamento <greg.casamento@gmail.com>
   This example is free software under the GNU GPL, version 3 or later.
 */
#import <AppKit/AppKit.h>
#import <AVFoundation/AVFoundation.h>
#include <time.h>
#include <math.h>
#ifdef HAVE_SDL
#include <SDL.h>
#endif

static double
ClockTime(void)
{
  struct timespec value;
  clock_gettime(CLOCK_MONOTONIC, &value);
  return value.tv_sec + value.tv_nsec / 1e9;
}

@interface VideoView : NSView
{
  NSImage *_image;
}

- (void) showSample: (GSAVSampleBuffer *)sample;

@end

@implementation VideoView

- (void) showSample: (GSAVSampleBuffer *)sample
{
  NSBitmapImageRep *bitmap;
  NSImage *image;
  NSData *data = [sample data];
  int width = [sample width], height = [sample height];
  bitmap = [[NSBitmapImageRep alloc]
    initWithBitmapDataPlanes: NULL pixelsWide: width pixelsHigh: height
    bitsPerSample: 8 samplesPerPixel: 3 hasAlpha: NO isPlanar: NO
    colorSpaceName: NSDeviceRGBColorSpace bytesPerRow: width * 3
    bitsPerPixel: 24];
  if (bitmap == nil || [data length] != (NSUInteger)width * height * 3)
    {
      RELEASE(bitmap);
      return;
    }
  memcpy([bitmap bitmapData], [data bytes], [data length]);
  image = [[NSImage alloc] initWithSize: NSMakeSize(width, height)];
  [image addRepresentation: bitmap];
  ASSIGN(_image, image);
  RELEASE(image);
  RELEASE(bitmap);
  [self setNeedsDisplay: YES];
}

- (void) drawRect: (NSRect)rect
{
  NSRect bounds = [self bounds];
  [[NSColor blackColor] set];
  NSRectFill(bounds);
  if (_image != nil)
    {
      NSSize size = [_image size];
      double scale = MIN(bounds.size.width / size.width,
                         bounds.size.height / size.height);
      NSRect target = NSMakeRect(0, 0, size.width * scale, size.height * scale);
      target.origin.x = (bounds.size.width - target.size.width) / 2;
      target.origin.y = (bounds.size.height - target.size.height) / 2;
      [_image drawInRect: target fromRect: NSZeroRect
        operation: NSCompositeSourceOver fraction: 1.0];
    }
}

- (void) dealloc
{
  DESTROY(_image);
  DEALLOC;
}

@end

@interface Player : NSObject
{
  NSWindow *_window;
  VideoView *_view;
  NSButton *_play;
  NSSlider *_seek;
  NSTextField *_label;
  NSTimer *_timer;
  NSString *_pendingPath;
  AVURLAsset *_asset;
  AVAssetReader *_reader;
  AVAssetReaderTrackOutput *_video;
  AVAssetReaderTrackOutput *_audio;
  GSAVSampleBuffer *_nextFrame;
  double _duration, _position, _anchor;
  BOOL _playing;
  NSUInteger _frames;
#ifdef HAVE_SDL
  SDL_AudioDeviceID _device;
#endif
}

- (void) open: (id)sender;
- (void) toggle: (id)sender;
- (void) seek: (id)sender;
- (BOOL) loadPath: (NSString *)path;
- (BOOL) resetAt: (double)position;
- (void) tick: (NSTimer *)timer;
- (void) smoke: (NSTimer *)timer;

@end

@implementation Player

- (BOOL) application: (NSApplication *)app openFile: (NSString *)path
{
  if (_window == nil)
    {
      ASSIGNCOPY(_pendingPath, path);
      return YES;
    }
  return [self loadPath: path];
}

- (void) applicationDidFinishLaunching: (NSNotification *)notification
{
  NSView *content;
  NSButton *open;
  NSMenu *menu;
  NSArray *args = [[NSProcessInfo processInfo] arguments];
  menu = AUTORELEASE([[NSMenu alloc] initWithTitle: @"VideoPlayer"]);
  [menu addItemWithTitle: @"Open…" action: @selector(open:)
          keyEquivalent: @"o"];
  [menu addItemWithTitle: @"Play/Pause" action: @selector(toggle:)
          keyEquivalent: @"p"];
  [menu addItemWithTitle: @"Quit" action: @selector(terminate:)
          keyEquivalent: @"q"];
  [NSApp setMainMenu: menu];
  _window = [[NSWindow alloc]
    initWithContentRect: NSMakeRect(100, 100, 800, 520)
    styleMask: NSTitledWindowMask | NSClosableWindowMask
      | NSResizableWindowMask | NSMiniaturizableWindowMask
    backing: NSBackingStoreBuffered defer: NO];
  [_window setReleasedWhenClosed: NO];
  [_window setTitle: @"GNUstep Video Player"];
  [_window setMinSize: NSMakeSize(480, 320)];
  content = [_window contentView];
  _view = [[VideoView alloc] initWithFrame: NSMakeRect(0, 64, 800, 456)];
  [_view setAutoresizingMask: NSViewWidthSizable | NSViewHeightSizable];
  [content addSubview: _view];
  open = AUTORELEASE([[NSButton alloc]
    initWithFrame: NSMakeRect(12, 12, 76, 32)]);
  [open setTitle: @"Open…"];
  [open setTarget: self];
  [open setAction: @selector(open:)];
  [content addSubview: open];
  _play = [[NSButton alloc] initWithFrame: NSMakeRect(96, 12, 76, 32)];
  [_play setTitle: @"Play"];
  [_play setTarget: self];
  [_play setAction: @selector(toggle:)];
  [_play setEnabled: NO];
  [content addSubview: _play];
  _seek = [[NSSlider alloc] initWithFrame: NSMakeRect(184, 16, 400, 24)];
  [_seek setAutoresizingMask: NSViewWidthSizable];
  [_seek setTarget: self];
  [_seek setAction: @selector(seek:)];
  [_seek setContinuous: NO];
  [_seek setEnabled: NO];
  [content addSubview: _seek];
  _label = [[NSTextField alloc] initWithFrame: NSMakeRect(596, 18, 192, 22)];
  [_label setAutoresizingMask: NSViewMinXMargin];
  [_label setEditable: NO];
  [_label setBordered: NO];
  [_label setDrawsBackground: NO];
  [_label setStringValue: @"Open a video file"];
  [content addSubview: _label];
#ifdef HAVE_SDL
  if (SDL_InitSubSystem(SDL_INIT_AUDIO) == 0)
    {
      SDL_AudioSpec desired;
      SDL_zero(desired);
      desired.freq = 48000;
      desired.format = AUDIO_F32SYS;
      desired.channels = 2;
      desired.samples = 1024;
      _device = SDL_OpenAudioDevice(NULL, 0, &desired, NULL, 0);
    }
#endif
  [_window makeKeyAndOrderFront: self];
  _timer = RETAIN([NSTimer scheduledTimerWithTimeInterval: 0.01
    target: self selector: @selector(tick:) userInfo: nil repeats: YES]);
  if (_pendingPath != nil) [self loadPath: _pendingPath];
  else if ([args count] > 1 && ![[args objectAtIndex: 1] hasPrefix: @"-"])
    {
      if (![self loadPath: [args objectAtIndex: 1]]
          && [args containsObject: @"--smoke"])
        exit(1);
    }
  if ([args containsObject: @"--smoke"])
    [NSTimer scheduledTimerWithTimeInterval: 0.4 target: self
      selector: @selector(smoke:) userInfo: nil repeats: NO];
}

- (void) pause
{
  if (_playing)
    _position = MIN(_duration, ClockTime() - _anchor);
  _playing = NO;
  [_play setTitle: @"Play"];
#ifdef HAVE_SDL
  if (_device) SDL_PauseAudioDevice(_device, 1);
#endif
}

- (BOOL) resetAt: (double)position
{
  NSArray *tracks;
  NSError *error = nil;
  [self pause];
  [_reader cancelReading];
  DESTROY(_nextFrame);
  DESTROY(_video);
  DESTROY(_audio);
  DESTROY(_reader);
#ifdef HAVE_SDL
  if (_device) SDL_ClearQueuedAudio(_device);
#endif
  _position = position;
  _reader = [[AVAssetReader alloc] initWithAsset: _asset error: &error];
  if (_reader == nil) goto failed;
  [_reader setTimeRange: CMTimeRangeMake(CMTimeMakeWithSeconds(position, 60000),
                                        kCMTimeIndefinite)];
  tracks = [_asset tracksWithMediaType: AVMediaTypeVideo];
  if ([tracks count] == 0) goto failed;
  _video = [[AVAssetReaderTrackOutput alloc]
    initWithTrack: [tracks objectAtIndex: 0]
    outputSettings: [NSDictionary dictionary]];
  [_reader addOutput: _video];
#ifdef HAVE_SDL
  tracks = [_asset tracksWithMediaType: AVMediaTypeAudio];
  if (_device && [tracks count] > 0)
    {
      NSDictionary *settings = [NSDictionary dictionaryWithObjectsAndKeys:
        [NSNumber numberWithInt: 48000], AVSampleRateKey,
        [NSNumber numberWithInt: 2], AVNumberOfChannelsKey, nil];
      _audio = [[AVAssetReaderTrackOutput alloc]
        initWithTrack: [tracks objectAtIndex: 0] outputSettings: settings];
      [_reader addOutput: _audio];
    }
#endif
  if (![_reader startReading]) goto failed;
  _nextFrame = [_video copyNextSampleBuffer];
  if (_nextFrame != nil)
    {
      [_view showSample: _nextFrame];
      _frames++;
    }
  [_seek setDoubleValue: position];
  return YES;
failed:
  [_label setStringValue: @"Cannot decode this file"];
  NSLog(@"Player: %@", error ? error : [_reader error]);
  [_play setEnabled: NO];
  [_seek setEnabled: NO];
  return NO;
}

- (BOOL) loadPath: (NSString *)path
{
  AVURLAsset *asset;
  [self pause];
  asset = [[AVURLAsset alloc] initWithURL: [NSURL fileURLWithPath: path]
                                options: nil];
  ASSIGN(_asset, asset);
  RELEASE(asset);
  _duration = CMTimeGetSeconds([_asset duration]);
  if (!isfinite(_duration) || _duration <= 0
      || [[_asset tracksWithMediaType: AVMediaTypeVideo] count] == 0)
    {
      [_label setStringValue: @"No playable video track"];
      [_play setEnabled: NO];
      [_seek setEnabled: NO];
      return NO;
    }
  [_seek setMaxValue: _duration];
  if (![self resetAt: 0]) return NO;
  [_window setTitle: [path lastPathComponent]];
  [_play setEnabled: YES];
  [_seek setEnabled: YES];
  [self toggle: nil];
  return YES;
}

- (void) open: (id)sender
{
  NSOpenPanel *panel = [NSOpenPanel openPanel];
  [self pause];
  [panel setCanChooseDirectories: NO];
  [panel setAllowsMultipleSelection: NO];
  if ([panel runModal] == NSOKButton)
    [self loadPath: [panel filename]];
}

- (void) toggle: (id)sender
{
  if (_playing) [self pause];
  else if (_reader != nil)
    {
      if (_position >= _duration && ![self resetAt: 0]) return;
      _anchor = ClockTime() - _position;
      _playing = YES;
      [_play setTitle: @"Pause"];
#ifdef HAVE_SDL
      if (_device) SDL_PauseAudioDevice(_device, 0);
#endif
    }
}

- (void) seek: (id)sender
{
  BOOL resume = _playing;
  double position = MIN([_seek doubleValue], MAX(0, _duration - 0.001));
  if ([self resetAt: position] && resume) [self toggle: nil];
}

- (void) tick: (NSTimer *)timer
{
  if (!_playing) return;
  _position = MIN(_duration, ClockTime() - _anchor);
  while (_nextFrame != nil
    && CMTimeGetSeconds([_nextFrame presentationTimeStamp]) <= _position)
    {
      [_view showSample: _nextFrame];
      _frames++;
      DESTROY(_nextFrame);
      _nextFrame = [_video copyNextSampleBuffer];
    }
#ifdef HAVE_SDL
  if (_device && _audio)
    {
      /* Keep at most a quarter second of stereo float PCM queued. */
      while (SDL_GetQueuedAudioSize(_device) < 48000 * 2 * 4 / 4)
        {
          GSAVSampleBuffer *sample = [_audio copyNextSampleBuffer];
          NSData *data;
          if (sample == nil) break;
          data = [sample data];
          if (SDL_QueueAudio(_device, [data bytes], [data length]) != 0)
            NSLog(@"Audio output: %s", SDL_GetError());
          RELEASE(sample);
        }
    }
#endif
  [_seek setDoubleValue: _position];
  [_label setStringValue: [NSString stringWithFormat: @"%.1f / %.1f s%@",
    _position, _duration,
#ifdef HAVE_SDL
    _device ? @"" : @" (silent)"
#else
    @" (silent)"
#endif
    ]];
  if ([_reader status] == AVAssetReaderStatusFailed)
    {
      [self pause];
      [_label setStringValue: @"Decode failed (see log)"];
      NSLog(@"Player: %@", [_reader error]);
    }
  else if (_position >= _duration) [self pause];
}

- (void) smoke: (NSTimer *)timer
{
  NSBitmapImageRep *bitmap;
  NSString *path = [[[NSProcessInfo processInfo] environment]
    objectForKey: @"PLAYER_SNAPSHOT"];
  if (_frames < 2 || !_playing)
    {
      NSLog(@"Smoke failed: frames=%lu playing=%d duration=%g status=%ld",
        (unsigned long)_frames, _playing, _duration, (long)[_reader status]);
      exit(2);
    }
  [self toggle: nil];
  if (_playing) exit(3);
  [_seek setDoubleValue: _duration / 2];
  [self seek: _seek];
  if (fabs(_position - _duration / 2) > 0.01 || _nextFrame == nil) exit(4);
  [self toggle: nil];
  if (!_playing) exit(5);
  [_view display];
  bitmap = [[_window contentView] bitmapImageRepForCachingDisplayInRect:
    [[_window contentView] bounds]];
  [[_window contentView] cacheDisplayInRect: [[_window contentView] bounds]
    toBitmapImageRep: bitmap];
  if (path && ![[bitmap representationUsingType: NSPNGFileType
    properties: [NSDictionary dictionary]] writeToFile: path atomically: YES])
    exit(6);
  NSLog(@"PASS: open, decode, play, pause, seek, resume and render");
  [NSApp terminate: self];
}

- (BOOL) applicationShouldTerminateAfterLastWindowClosed: (NSApplication *)app
{
  return YES;
}

- (void) applicationWillTerminate: (NSNotification *)notification
{
  [_timer invalidate];
  [_reader cancelReading];
#ifdef HAVE_SDL
  if (_device) SDL_CloseAudioDevice(_device);
  SDL_QuitSubSystem(SDL_INIT_AUDIO);
#endif
}

- (void) dealloc
{
  [_timer invalidate];
  DESTROY(_timer);
  DESTROY(_nextFrame);
  DESTROY(_audio);
  DESTROY(_video);
  DESTROY(_reader);
  DESTROY(_asset);
  DESTROY(_pendingPath);
  DESTROY(_view);
  DESTROY(_play);
  DESTROY(_seek);
  DESTROY(_label);
  DESTROY(_window);
  DEALLOC;
}

@end

int
main(int argc, char **argv)
{
  CREATE_AUTORELEASE_POOL(pool);
  Player *player = [[Player alloc] init];
  [NSApplication sharedApplication];
  [NSApp setDelegate: player];
  [NSApp run];
  RELEASE(player);
  RELEASE(pool);
  return 0;
}

