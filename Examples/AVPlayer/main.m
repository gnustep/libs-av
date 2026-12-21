/* Copyright (C) 2026 Free Software Foundation, Inc.
   SPDX-License-Identifier: GPL-3.0-or-later
   Author: Gregory Casamento <greg.casamento@gmail.com>
   This example is free software under the GNU GPL, version 3 or later.
 */
#import <AppKit/AppKit.h>
#import <AVFoundation/AVFoundation.h>
#include <math.h>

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
  AVPlayer *_player;
  AVPlayerItemVideoOutput *_output;
  double _duration;
  NSUInteger _frames;
}

- (void) open: (id)sender;
- (void) toggle: (id)sender;
- (void) seek: (id)sender;
- (BOOL) loadPath: (NSString *)path;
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
  menu = AUTORELEASE([[NSMenu alloc] initWithTitle: @"AVPlayer"]);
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
  [_window setTitle: @"GNUstep AVPlayer"];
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
  _player = [AVPlayer new];
  _output = [AVPlayerItemVideoOutput new];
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

- (BOOL) loadPath: (NSString *)path
{
  AVPlayerItem *item = [AVPlayerItem playerItemWithURL:
    [NSURL fileURLWithPath: path]];
  [_player replaceCurrentItemWithPlayerItem: nil];
  _duration = CMTimeGetSeconds([item duration]);
  if (_duration <= 0 ||
      ![[[item asset] tracksWithMediaType: AVMediaTypeVideo] count])
    {
      [_label setStringValue: @"No playable video track"];
      [_play setEnabled: NO];
      [_seek setEnabled: NO];
      return NO;
    }
  [item addOutput: _output];
  [_player replaceCurrentItemWithPlayerItem: item];
  [_seek setMaxValue: _duration];
  [_window setTitle: [path lastPathComponent]];
  [_play setEnabled: YES];
  [_seek setEnabled: YES];
  [_player play];
  [self tick: nil];
  return [_player status] == AVPlayerStatusReadyToPlay;
}

- (void) open: (id)sender
{
  NSOpenPanel *panel = [NSOpenPanel openPanel];
  [_player pause];
  [panel setCanChooseDirectories: NO];
  [panel setAllowsMultipleSelection: NO];
  if ([panel runModal] == NSOKButton)
    [self loadPath: [panel filename]];
}

- (void) toggle: (id)sender
{
  if ([_player rate]) [_player pause];
  else
    {
      if (CMTimeGetSeconds([_player currentTime]) >= _duration)
        [_player seekToTime: kCMTimeZero];
      [_player play];
    }
  [self tick: nil];
}

- (void) seek: (id)sender
{
  [_player seekToTime: CMTimeMakeWithSeconds([_seek doubleValue], 1000)];
  [self tick: nil];
}

/* Only refresh the view and controls. Playback runs independently. */
- (void) tick: (NSTimer *)timer
{
  CMTime time = [_player currentTime];
  double position = CMTimeGetSeconds(time);
  if (![_player currentItem]) return;
  [_play setTitle: [_player rate] ? @"Pause" : @"Play"];
  if ([_player status] == AVPlayerStatusFailed)
    {
      if ([_play isEnabled]) NSLog(@"Player: %@", [_player error]);
      [_label setStringValue: @"Decode failed (see log)"];
      [_play setEnabled: NO];
      [_seek setEnabled: NO];
      return;
    }
  if ([_output hasNewPixelBufferForItemTime: time])
    {
      GSAVSampleBuffer *sample = [_output copySampleBufferForItemTime: time
        itemTimeForDisplay: NULL];
      [_view showSample: sample];
      RELEASE(sample);
      _frames++;
    }
  [_seek setDoubleValue: position];
  [_label setStringValue: [NSString stringWithFormat: @"%.1f / %.1f s%@",
    position, _duration, [_player hasAudioOutput] ? @"" : @" (silent)"]];
}

- (void) smoke: (NSTimer *)timer
{
  NSBitmapImageRep *bitmap;
  NSString *path = [[[NSProcessInfo processInfo] environment]
    objectForKey: @"PLAYER_SNAPSHOT"];
  if (_frames < 2 || ![_player rate])
    {
      NSLog(@"Smoke failed: frames=%lu playing=%d duration=%g status=%ld",
        (unsigned long)_frames, [_player rate] != 0, _duration, (long)[_player status]);
      exit(2);
    }
  [self toggle: nil];
  if ([_player rate] != 0) exit(3);
  NSUInteger beforeSeek = _frames;
  [_seek setDoubleValue: _duration / 2];
  [self seek: _seek];
  if (fabs(CMTimeGetSeconds([_player currentTime]) - _duration / 2) > 0.01
      || _frames == beforeSeek) exit(4);
  [self toggle: nil];
  if (![_player rate]) exit(5);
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
  [_player pause];
}

- (void) dealloc
{
  [_timer invalidate];
  DESTROY(_timer);
  DESTROY(_player);
  DESTROY(_output);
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

