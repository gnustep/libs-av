/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVRenderedCaptionImage.h>
#import <AVFoundation/GSAVSampleBuffer.h>
#ifdef AVFOUNDATION_HAVE_CAIRO
#include <cairo.h>
#ifdef AVFOUNDATION_HAVE_PANGO
#include <pango/pangocairo.h>
#endif
#endif

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVRenderedCaptionImage
@synthesize text = _text;
@synthesize image = _image;
@synthesize timeRange = _timeRange;

- (id) initWithText: (NSString *)text timeRange: (CMTimeRange)range
{
  return [self initWithText: text timeRange: range width: 640 fontSize: 24];
}

- (id) initWithText: (NSString *)text timeRange: (CMTimeRange)range
              width: (int)width fontSize: (int)size
{
  if (!(self = [super init]))
    return nil;
#ifdef AVFOUNDATION_HAVE_CAIRO
  if (![text length] || width <= 0)
    {
      RELEASE(self);
      return nil;
    }
  ASSIGNCOPY(_text, text);
  _timeRange = range;
  int height;
  cairo_surface_t *surface;
  cairo_t *cr;
#ifdef AVFOUNDATION_HAVE_PANGO
  PangoContext *context = pango_font_map_create_context(
    pango_cairo_font_map_get_default());
  PangoLayout *layout = pango_layout_new(context);
  PangoFontDescription *font = pango_font_description_from_string("Sans");
  pango_font_description_set_absolute_size(font, size * PANGO_SCALE);
  pango_layout_set_font_description(layout, font);
  pango_font_description_free(font);
  pango_layout_set_width(layout, MAX(1, width - size) * PANGO_SCALE);
  pango_layout_set_wrap(layout, PANGO_WRAP_WORD_CHAR);
  pango_layout_set_alignment(layout, PANGO_ALIGN_CENTER);
  pango_layout_set_text(layout, [text UTF8String], -1);
  int textHeight;
  pango_layout_get_pixel_size(layout, NULL, &textHeight);
  height = MAX(size * 2, MIN(textHeight, size * 10) + size / 2);
#else
  NSArray *lines = [text componentsSeparatedByString: @"\n"];
  height = size * 2 + (MIN([lines count], 8) - 1) * size * 5 / 4;
#endif
  surface = cairo_image_surface_create(CAIRO_FORMAT_RGB24, width, height);
  cr = cairo_create(surface);
  cairo_set_source_rgb(cr, 1, 1, 1);
#ifdef AVFOUNDATION_HAVE_PANGO
  cairo_move_to(cr, size / 2.0, MAX(0, height - textHeight) / 2.0);
  pango_cairo_show_layout(cr, layout);
  g_object_unref(layout);
  g_object_unref(context);
#else
  cairo_set_font_size(cr, size);
  double y = size * 1.35;
  for (NSString *line in lines)
    {
      cairo_text_extents_t bounds;
      cairo_text_extents(cr, [line UTF8String], &bounds);
      cairo_move_to(cr, (width - bounds.width) / 2 - bounds.x_bearing, y);
      cairo_show_text(cr, [line UTF8String]);
      y += size * 1.25;
      if (y > height) break;
    }
#endif
  cairo_surface_flush(surface);
  if (cairo_status(cr) == CAIRO_STATUS_SUCCESS)
    {
      uint32_t *pixels = (uint32_t *)cairo_image_surface_get_data(surface);
      NSMutableData *d = [NSMutableData dataWithLength: width * height * 3];
      unsigned char *rgb = [d mutableBytes];
      for (int i = 0; i < width * height; i++)
        {
          rgb[i * 3] = pixels[i] >> 16;
          rgb[i * 3 + 1] = pixels[i] >> 8;
          rgb[i * 3 + 2] = pixels[i];
        }
      ASSIGN(_image, [GSAVSampleBuffer sampleBufferWithRGB24Data: d
                                                           width: width
                                                          height: height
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
