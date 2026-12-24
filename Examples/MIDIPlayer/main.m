/* Copyright (C) 2026 Free Software Foundation, Inc.
   SPDX-License-Identifier: GPL-3.0-or-later
   Author: Gregory Casamento <greg.casamento@gmail.com>
   This example is free software under the GNU GPL, version 3 or later.
 */
#include <math.h>
#import <AppKit/AppKit.h>
#import <AVFoundation/AVFoundation.h>

#ifdef HAVE_SDL
#include <SDL.h>
#endif

@interface MIDIController : NSObject
{
  NSWindow *_window;
  NSTextField *_status;
  NSTextField *_bankLabel;
  NSButton *_play;
  NSButton *_stop;
  NSSlider *_rate;
  NSTimer *_timer;
  AVMIDIPlayer *_player;
  NSURL *_bankURL;
  NSString *_path;
  BOOL _wasPlaying;
}

- (BOOL) loadPath: (NSString *)path;
- (void) open: (id)sender;
- (void) chooseBank: (id)sender;
- (void) play: (id)sender;
- (void) stop: (id)sender;
- (void) changeRate: (id)sender;
- (void) tick: (NSTimer *)timer;
- (void) smoke: (NSTimer *)timer;

@end

static NSButton *
AddButton(NSView *view, NSString *title, CGFloat x, id target, SEL action)
{
  NSButton *button = AUTORELEASE([[NSButton alloc]
    initWithFrame: NSMakeRect(x, 18, 110, 32)]);
  [button setTitle: title];
  [button setTarget: target];
  [button setAction: action];
  [view addSubview: button];
  return button;
}

static NSTextField *
AddLabel(NSView *view, NSRect frame, NSString *text)
{
  NSTextField *label = AUTORELEASE([[NSTextField alloc] initWithFrame: frame]);
  [label setEditable: NO];
  [label setBordered: NO];
  [label setDrawsBackground: NO];
  [label setStringValue: text];
  [view addSubview: label];
  return label;
}

@implementation MIDIController

- (BOOL) application: (NSApplication *)app openFile: (NSString *)path
{
  if (_window == nil)
    {
      ASSIGNCOPY(_path, path);
      return YES;
    }
  return [self loadPath: path];
}

- (void) applicationDidFinishLaunching: (NSNotification *)notification
{
  NSView *content;
  NSMenu *menu;
  NSArray *args = [[NSProcessInfo processInfo] arguments];

  menu = AUTORELEASE([[NSMenu alloc] initWithTitle: @"MIDIPlayer"]);
  [menu addItemWithTitle: @"Open…" action: @selector(open:)
          keyEquivalent: @"o"];
  [menu addItemWithTitle: @"Sound Bank…" action: @selector(chooseBank:)
          keyEquivalent: @"b"];
  [menu addItemWithTitle: @"Quit" action: @selector(terminate:)
          keyEquivalent: @"q"];
  [NSApp setMainMenu: menu];
  _window = [[NSWindow alloc]
    initWithContentRect: NSMakeRect(100, 100, 540, 220)
    styleMask: NSTitledWindowMask | NSClosableWindowMask
      | NSMiniaturizableWindowMask
    backing: NSBackingStoreBuffered defer: NO];
  [_window setReleasedWhenClosed: NO];
  [_window setTitle: @"GNUstep MIDI Player"];
  content = [_window contentView];
  _status = RETAIN(AddLabel(content, NSMakeRect(16, 142, 508, 62),
    @"Open a MIDI file"));
  _bankLabel = RETAIN(AddLabel(content, NSMakeRect(16, 112, 508, 24),
    @"Sound bank: system default"));
  AddLabel(content, NSMakeRect(16, 73, 175, 24), @"Speed (0.5× to 2×)");
  _rate = [[NSSlider alloc] initWithFrame: NSMakeRect(195, 73, 325, 24)];
  [_rate setMinValue: 0.5];
  [_rate setMaxValue: 2.0];
  [_rate setDoubleValue: 1.0];
  [_rate setTarget: self];
  [_rate setAction: @selector(changeRate:)];
  [content addSubview: _rate];
  AddButton(content, @"Open…", 16, self, @selector(open:));
  _play = RETAIN(AddButton(content, @"Play", 142, self, @selector(play:)));
  _stop = RETAIN(AddButton(content, @"Stop", 268, self, @selector(stop:)));
  AddButton(content, @"Sound Bank…", 394, self, @selector(chooseBank:));
  [_play setEnabled: NO];
  [_stop setEnabled: NO];
  if ([args count] > 2 && ![[args objectAtIndex: 2] hasPrefix: @"-"])
    {
      _bankURL = RETAIN([NSURL fileURLWithPath: [args objectAtIndex: 2]]);
      [_bankLabel setStringValue: [NSString stringWithFormat: @"Sound bank: %@",
        [[_bankURL path] lastPathComponent]]];
    }
  [_window makeKeyAndOrderFront: self];
  _timer = RETAIN([NSTimer scheduledTimerWithTimeInterval: 0.1
    target: self selector: @selector(tick:) userInfo: nil repeats: YES]);
  if (_path != nil)
    [self loadPath: _path];
  else if ([args count] > 1 && ![[args objectAtIndex: 1] hasPrefix: @"-"])
    [self loadPath: [args objectAtIndex: 1]];
  if ([args containsObject: @"--smoke"])
    [NSTimer scheduledTimerWithTimeInterval: 0.8 target: self
      selector: @selector(smoke:) userInfo: nil repeats: NO];
}

- (BOOL) loadPath: (NSString *)path
{
  NSError *error = nil;

  [self stop: nil];
  DESTROY(_player);
  ASSIGNCOPY(_path, path);
  _player = [[AVMIDIPlayer alloc]
    initWithContentsOfURL: [NSURL fileURLWithPath: _path]
    soundBankURL: _bankURL error: &error];
  [_play setEnabled: _player != nil];
  if (_player == nil)
    {
      [_status setStringValue: error ? [error localizedDescription]
        : @"Unable to load MIDI file"];
      NSLog(@"MIDI player: %@", error);
      return NO;
    }
  [_window setTitle: [_path lastPathComponent]];
  [self play: nil];
  return YES;
}

- (void) open: (id)sender
{
  NSOpenPanel *panel = [NSOpenPanel openPanel];

  [panel setCanChooseDirectories: NO];
  [panel setAllowsMultipleSelection: NO];
  if ([panel runModalForTypes: [NSArray arrayWithObjects: @"mid", @"midi",
      nil]] == NSOKButton)
    [self loadPath: [panel filename]];
}

- (void) chooseBank: (id)sender
{
  NSOpenPanel *panel = [NSOpenPanel openPanel];

  [panel setCanChooseDirectories: NO];
  [panel setAllowsMultipleSelection: NO];
  if ([panel runModalForTypes: [NSArray arrayWithObjects: @"sf2", @"sf3",
      nil]] == NSOKButton)
    {
      ASSIGN(_bankURL, [NSURL fileURLWithPath: [panel filename]]);
      [_bankLabel setStringValue: [NSString stringWithFormat: @"Sound bank: %@",
        [[panel filename] lastPathComponent]]];
      if (_path != nil) [self loadPath: _path];
    }
}

- (void) play: (id)sender
{
  if (_player == nil) return;
  if ([_player isPlaying])
    {
      [_player stop];
      _wasPlaying = NO;
      [_play setTitle: @"Resume"];
      [_status setStringValue: [NSString stringWithFormat:
        @"Paused at %.1f s", [_player currentPosition]]];
      return;
    }
  [_player setRate: [_rate floatValue]];
  [_player play: nil];
  _wasPlaying = [_player isPlaying];
  [_play setTitle: _wasPlaying ? @"Pause" : @"Play"];
  [_stop setEnabled: _wasPlaying];
  if (!_wasPlaying)
    {
      NSError *error = [_player error];
      [_status setStringValue: error ? [error localizedDescription]
        : @"Unable to start MIDI playback"];
      NSLog(@"MIDI player: %@", error);
    }
}

- (void) stop: (id)sender
{
  [_player stop];
  [_player setCurrentPosition: 0.0];
  _wasPlaying = NO;
  [_play setTitle: @"Play"];
  [_play setEnabled: _player != nil];
  [_stop setEnabled: NO];
  [_status setStringValue: @"Stopped — Play restarts from the beginning"];
}

- (void) changeRate: (id)sender
{
  [_player setRate: [_rate floatValue]];
}

- (void) tick: (NSTimer *)timer
{
  if ([_player isPlaying])
    [_status setStringValue: [NSString stringWithFormat:
      @"Playing: %.1f s   Speed: %.2f×", [_player currentPosition],
      [_player rate]]];
  else if (_wasPlaying)
    {
      [self stop: nil];
      [_status setStringValue: [_player error]
        ? [[_player error] localizedDescription] : @"Finished"];
    }
}

- (void) smoke: (NSTimer *)timer
{
  NSTimeInterval paused;
  NSTimeInterval resumed;

  if (![_player isPlaying] || [_player currentPosition] <= 0) exit(2);
  [self play: _play]; /* Pause */
  paused = [_player currentPosition];
  [NSThread sleepForTimeInterval: 0.2];
  if ([_player isPlaying] || paused <= 0 || [_player currentPosition] != paused)
    exit(3);

  [_rate setDoubleValue: 1.5];
  [self changeRate: _rate];
  if ([_player rate] != 1.5f || fabs([_player currentPosition] - paused) > 0.01)
    exit(4);
  [self play: _play]; /* Resume */
  [NSThread sleepForTimeInterval: 0.2];
  resumed = [_player currentPosition];
  NSLog(@"Paused at %.3f s, resumed to %.3f s", paused, resumed);
  if (![_player isPlaying] || resumed <= paused || resumed > paused + 0.6)
    exit(5);

  [self play: _play];
  [self stop: _stop];
  if ([_player isPlaying] || [_player currentPosition] != 0.0) exit(6);
  [self play: _play];
  [NSThread sleepForTimeInterval: 0.2];
  if (![_player isPlaying] || [_player currentPosition] <= 0
      || [_player currentPosition] >= paused) exit(7);
  NSLog(@"PASS: MIDI progress, pause, speed change, resume, stop and rewind");
  [NSApp terminate: self];
}

- (BOOL) applicationShouldTerminateAfterLastWindowClosed: (NSApplication *)app
{
  return YES;
}

- (void) applicationWillTerminate: (NSNotification *)notification
{
  [_timer invalidate];
  [_player stop];
}

- (void) dealloc
{
  [_timer invalidate];
  DESTROY(_timer);
  [_player stop];
  DESTROY(_player);
  DESTROY(_bankURL);
  DESTROY(_path);
  DESTROY(_status);
  DESTROY(_bankLabel);
  DESTROY(_play);
  DESTROY(_stop);
  DESTROY(_rate);
  DESTROY(_window);
  DEALLOC;
}

@end

int
main(int argc, char **argv)
{
  CREATE_AUTORELEASE_POOL(pool);
  MIDIController *controller = [[MIDIController alloc] init];

#ifdef HAVE_SDL
  /* FluidSynth's SDL2 driver requires its caller to initialize audio. */
  if ([[[[NSProcessInfo processInfo] environment]
      objectForKey: @"AVFOUNDATION_FLUIDSYNTH_AUDIO_DRIVER"]
      isEqualToString: @"sdl2"])
    {
      if (SDL_InitSubSystem(SDL_INIT_AUDIO) != 0)
        {
          NSLog(@"SDL audio initialization failed: %s", SDL_GetError());
          RELEASE(controller);
          RELEASE(pool);
          return 1;
        }
    }
#endif
  [NSApplication sharedApplication];
  [NSApp setDelegate: controller];
  [NSApp run];
  RELEASE(controller);
#ifdef HAVE_SDL
  SDL_QuitSubSystem(SDL_INIT_AUDIO);
#endif
  RELEASE(pool);
  return 0;
}

