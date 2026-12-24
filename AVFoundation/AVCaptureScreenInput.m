/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVCaptureScreenInput.h>
#import <AVFoundation/GSAVSampleBuffer.h>
#import <AVFoundation/AVMediaFormat.h>
#import <AVFoundation/AVCaptureInputPort.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)
#ifdef AVFOUNDATION_HAVE_X11
#include <X11/Xlib.h>
#include <X11/Xutil.h>
static unsigned char
GSAVComponent(unsigned long p, unsigned long mask)
{
  return mask ? ((uint64_t)(p & mask) * 255) / mask : 0;
}
#endif

@implementation AVCaptureScreenInput
@synthesize displayID = _displayID;
@synthesize minFrameDuration = _minFrameDuration;

- (id) init
{
  if ((self = [super init]))
    {
      _minFrameDuration = CMTimeMake(1, 15);
      AVCaptureInputPort *port = AUTORELEASE(
        [[AVCaptureInputPort alloc] initWithMediaType: AVMediaTypeVideo]);
      ASSIGN(_ports, [NSArray arrayWithObject: port]);
    }
  return self;
}

- (id) initWithDisplayID: (unsigned)displayID
{
  if ((self = [self init]))
    _displayID = displayID;
  return self;
}

- (GSAVSampleBuffer *) copySampleBufferAtTime: (CMTime)time
{
#ifdef AVFOUNDATION_HAVE_X11
  Display *display = XOpenDisplay(NULL);
  if (!display)
    return nil;
  if (_displayID >= (unsigned)ScreenCount(display))
    {
      XCloseDisplay(display);
      return nil;
    }
  int w = DisplayWidth(display, _displayID),
      h = DisplayHeight(display, _displayID);
  XImage *image = XGetImage(display, RootWindow(display, _displayID), 0, 0, w, h,
                            AllPlanes, ZPixmap);
  if (!image)
    {
      XCloseDisplay(display);
      return nil;
    }
  NSMutableData *data = [NSMutableData dataWithLength: (NSUInteger)w * h * 3];
  unsigned char *rgb = [data mutableBytes];
  for (int y = 0; y < h; y++)
    for (int x = 0; x < w; x++)
      {
        unsigned long pixel = XGetPixel(image, x, y);
        *rgb++ = GSAVComponent(pixel, image->red_mask);
        *rgb++ = GSAVComponent(pixel, image->green_mask);
        *rgb++ = GSAVComponent(pixel, image->blue_mask);
      }
  XDestroyImage(image);
  XCloseDisplay(display);
  return RETAIN([GSAVSampleBuffer sampleBufferWithRGB24Data: data
                                                      width: w
                                                     height: h
                                           presentationTime: time
                                                   duration: _minFrameDuration]);
#else
  return nil;
#endif
}

@end
#endif
