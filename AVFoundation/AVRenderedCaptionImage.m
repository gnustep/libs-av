/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVRenderedCaptionImage.h>
#import <AVFoundation/GSAVSampleBuffer.h>
#ifdef AVFOUNDATION_HAVE_CAIRO
#include <cairo.h>
#endif

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVRenderedCaptionImage
@synthesize text = _text;
@synthesize image = _image;
@synthesize timeRange = _timeRange;

- (id) initWithText: (NSString *)text timeRange: (CMTimeRange)range
{
  if (!(self = [super init]))
    return nil;
#ifdef AVFOUNDATION_HAVE_CAIRO
  if (![text length])
    {
      RELEASE(self);
      return nil;
    }
  ASSIGNCOPY(_text, text);
  _timeRange = range;
  cairo_surface_t *surface
    = cairo_image_surface_create(CAIRO_FORMAT_RGB24, 640, 48);
  cairo_t *cr = cairo_create(surface);
  cairo_set_font_size(cr, 24);
  cairo_set_source_rgb(cr, 1, 1, 1);
  cairo_move_to(cr, 8, 32);
  cairo_show_text(cr, [text UTF8String]);
  cairo_surface_flush(surface);
  if (cairo_status(cr) == CAIRO_STATUS_SUCCESS)
    {
      uint32_t *pixels = (uint32_t *)cairo_image_surface_get_data(surface);
      NSMutableData *d = [NSMutableData dataWithLength: 640 * 48 * 3];
      unsigned char *rgb = [d mutableBytes];
      for (int i = 0; i < 640 * 48; i++)
        {
          rgb[i * 3] = pixels[i] >> 16;
          rgb[i * 3 + 1] = pixels[i] >> 8;
          rgb[i * 3 + 2] = pixels[i];
        }
      ASSIGN(_image, [GSAVSampleBuffer sampleBufferWithRGB24Data: d
                                                           width: 640
                                                          height: 48
                                                presentationTime: range.start
                                                        duration: range.duration]);
    }
  cairo_destroy(cr);
  cairo_surface_destroy(surface);
#endif
  if (!_image)
    {
      RELEASE(self);
      return nil;
    }
  return self;
}

- (void) dealloc
{
  RELEASE(_text);
  RELEASE(_image);
  DEALLOC
}

@end
#endif
