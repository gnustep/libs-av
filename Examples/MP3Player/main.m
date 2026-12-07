/* Copyright (C) 2026 Free Software Foundation, Inc.
   SPDX-License-Identifier: GPL-3.0-or-later
   This example is free software under the GNU GPL, version 3 or later.
 */
#import <AppKit/AppKit.h>
#import <AVFoundation/AVFoundation.h>
#include <math.h>

@interface MP3Controller : NSObject
{
  NSWindow *_window;
  NSTextField *_status;
  NSButton *_play;
  NSButton *_stop;
  NSSlider *_seek;
  NSSlider *_volume;
  NSTimer *_timer;
  AVAudioPlayer *_player;
  NSString *_path;
}
- (BOOL) loadPath: (NSString *)path;
- (void) open: (id)sender;
- (void) play: (id)sender;
- (void) stop: (id)sender;
- (void) seek: (id)sender;
- (void) volume: (id)sender;
- (void) tick: (NSTimer *)timer;
- (void) smoke: (NSTimer *)timer;
@end

static NSTextField *Label(NSView *view, NSRect frame, NSString *text)
{
  NSTextField *label = AUTORELEASE([[NSTextField alloc] initWithFrame: frame]);
  [label setEditable: NO];
  [label setBordered: NO];
  [label setDrawsBackground: NO];
  [label setStringValue: text];
  [view addSubview: label];
  return label;
}
static NSButton *Button(NSView *view, NSString *title, CGFloat x,
                        id target, SEL action)
{
  NSButton *button = AUTORELEASE([[NSButton alloc]
    initWithFrame: NSMakeRect(x, 18, 110, 32)]);
  [button setTitle: title];
  [button setTarget: target];
  [button setAction: action];
  [view addSubview: button];
  return button;
}
@implementation MP3Controller
- (BOOL) application: (NSApplication *)app openFile: (NSString *)path
{
  if (!_window) { ASSIGNCOPY(_path, path); return YES; }
  return [self loadPath: path];
}
- (void) applicationDidFinishLaunching: (NSNotification *)notification
{
  NSArray *args = [[NSProcessInfo processInfo] arguments];
  NSMenu *menu = AUTORELEASE([[NSMenu alloc] initWithTitle: @"MP3Player"]);
  NSView *view;
  id<NSMenuItem> item = [menu addItemWithTitle: @"Open…"
    action: @selector(open:) keyEquivalent: @"o"];
  [item setTarget: self];
  [menu addItemWithTitle: @"Quit" action: @selector(terminate:) keyEquivalent: @"q"];
  [NSApp setMainMenu: menu];
  _window = [[NSWindow alloc] initWithContentRect: NSMakeRect(100, 100, 540, 220)
    styleMask: NSTitledWindowMask | NSClosableWindowMask | NSMiniaturizableWindowMask
    backing: NSBackingStoreBuffered defer: NO];
  [_window setReleasedWhenClosed: NO];
  [_window setTitle: @"GNUstep MP3 Player"];
  view = [_window contentView];
  _status = RETAIN(Label(view, NSMakeRect(16, 158, 508, 46), @"Open an MP3 file"));
  _seek = [[NSSlider alloc] initWithFrame: NSMakeRect(16, 118, 508, 24)];
  [_seek setMinValue: 0];
  [_seek setTarget: self];
  [_seek setAction: @selector(seek:)];
  [_seek setContinuous: NO];
  [_seek setEnabled: NO];
  [view addSubview: _seek];
  Label(view, NSMakeRect(16, 75, 80, 24), @"Volume");
  _volume = [[NSSlider alloc] initWithFrame: NSMakeRect(100, 75, 424, 24)];
  [_volume setMinValue: 0];
  [_volume setMaxValue: 1];
  [_volume setDoubleValue: 1];
  [_volume setTarget: self];
  [_volume setAction: @selector(volume:)];
  [view addSubview: _volume];
  Button(view, @"Open…", 16, self, @selector(open:));
  _play = RETAIN(Button(view, @"Play", 142, self, @selector(play:)));
  _stop = RETAIN(Button(view, @"Stop", 268, self, @selector(stop:)));
  [_play setEnabled: NO];
  [_stop setEnabled: NO];
  [_window makeKeyAndOrderFront: self];
  _timer = RETAIN([NSTimer scheduledTimerWithTimeInterval: 0.1 target: self
    selector: @selector(tick:) userInfo: nil repeats: YES]);
  if (_path) [self loadPath: _path];
  else if ([args count] > 1 && ![[args objectAtIndex: 1] hasPrefix: @"-"])
    [self loadPath: [args objectAtIndex: 1]];
  if ([args containsObject: @"--smoke"])
    [NSTimer scheduledTimerWithTimeInterval: 0.8 target: self
      selector: @selector(smoke:) userInfo: nil repeats: NO];
}
- (BOOL) loadPath: (NSString *)path
{
  NSError *error = nil;
  [_player stop];
  DESTROY(_player);
  ASSIGNCOPY(_path, path);
  _player = [[AVAudioPlayer alloc]
    initWithContentsOfURL: [NSURL fileURLWithPath: _path] error: &error];
  [_play setEnabled: _player != nil];
  [_stop setEnabled: _player != nil];
  [_seek setEnabled: _player != nil];
  [_seek setDoubleValue: 0];
  if (!_player)
    {
      [_status setStringValue: [error localizedDescription] ?: @"Unable to load audio"];
      return NO;
    }
  [_window setTitle: [_path lastPathComponent]];
  [_seek setMaxValue: [_player duration]];
  [self volume: nil];
  [self play: nil];
  return YES;
}
- (void) open: (id)sender
{
  NSOpenPanel *panel = [NSOpenPanel openPanel];
  [panel setCanChooseDirectories: NO];
  [panel setAllowsMultipleSelection: NO];
  if ([panel runModalForTypes: [NSArray arrayWithObject: @"mp3"]] == NSOKButton)
    [self loadPath: [panel filename]];
}
- (void) play: (id)sender
{
  if ([_player isPlaying]) [_player pause];
  else [_player play];
  [self tick: nil];
}
- (void) stop: (id)sender
{
  [_player stop];
  [_player setCurrentTime: 0];
  [self tick: nil];
}
- (void) seek: (id)sender
{
  [_player setCurrentTime: [_seek doubleValue]];
  [self tick: nil];
}
- (void) volume: (id)sender { [_player setVolume: [_volume floatValue]]; }
- (void) tick: (NSTimer *)timer
{
  if (!_player) return;
  [_play setTitle: [_player isPlaying] ? @"Pause" : @"Play"];
  [_seek setDoubleValue: [_player currentTime]];
  [_status setStringValue: [_player error] ? [[_player error] localizedDescription]
    : [NSString stringWithFormat: @"%@   %.1f / %.1f seconds",
      [_player isPlaying] ? @"Playing" : @"Paused / stopped",
      [_player currentTime], [_player duration]]];
}
- (void) smoke: (NSTimer *)timer
{
  if (![_player isPlaying] || [_player currentTime] <= 0) exit(2);
  [self play: nil];
  if ([_player isPlaying]) exit(3);
  [_seek setDoubleValue: 2];
  [self seek: nil];
  if (fabs([_player currentTime] - 2) > 0.01) exit(4);
  [_volume setDoubleValue: 0.3];
  [self volume: nil];
  if (fabs([_player volume] - 0.3) > 0.01) exit(5);
  [self play: nil];
  if (![_player isPlaying]) exit(6);
  [self stop: nil];
  if ([_player isPlaying] || [_player currentTime] != 0) exit(7);
  NSLog(@"PASS: MP3 open, play, progress, pause, seek, volume, resume and stop");
  [NSApp terminate: self];
}
- (BOOL) applicationShouldTerminateAfterLastWindowClosed: (NSApplication *)app
{ return YES; }
- (void) applicationWillTerminate: (NSNotification *)notification
{ [_timer invalidate]; [_player stop]; }
- (void) dealloc
{
  [_timer invalidate];
  [_player stop];
  RELEASE(_timer); RELEASE(_player); RELEASE(_path); RELEASE(_window);
  RELEASE(_status); RELEASE(_play); RELEASE(_stop); RELEASE(_seek); RELEASE(_volume);
  [super dealloc];
}
@end
int main(int argc, char **argv)
{
  CREATE_AUTORELEASE_POOL(pool);
  MP3Controller *controller = [MP3Controller new];
  [NSApplication sharedApplication];
  [NSApp setDelegate: controller];
  [NSApp run];
  RELEASE(controller);
  RELEASE(pool);
  return 0;
}
