/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import "GSAVMediaBackendPrivate.h"
#include <limits.h>
#include <math.h>
#include <stdlib.h>
#include <unistd.h>

#ifdef AVFOUNDATION_HAVE_FFMPEG_MEDIA
#include <libavformat/avformat.h>
#include <libavcodec/avcodec.h>
#include <libavutil/audio_fifo.h>
#include <libavutil/imgutils.h>
#include <libavutil/opt.h>
#include <libavutil/pixdesc.h>
#include <libswscale/swscale.h>
#include <libswresample/swresample.h>

#endif

NSError *
GSAVMediaError(NSString *message, int result)
{
#ifdef AVFOUNDATION_HAVE_FFMPEG_MEDIA
  char description[AV_ERROR_MAX_STRING_SIZE];

  if (result < 0)
    {
      av_strerror(result, description, sizeof(description));
      message = [message stringByAppendingFormat: @": %s", description];
    }
#endif
  return [NSError errorWithDomain: AVFoundationErrorDomain
    code: GSAVMediaBackendAvailable() ? AVErrorUnknown
      : AVErrorOperationNotSupportedForAsset
    userInfo: [NSDictionary dictionaryWithObject: message
      forKey: NSLocalizedDescriptionKey]];
}

BOOL
GSAVValidateTimeRange(CMTimeRange range)
{
  return AVTimeIsNumeric(range.start) && range.start.epoch == 0
    && range.start.value >= 0
    && ((range.duration.flags & kCMTimeFlags_Indefinite)
      || (AVTimeIsNumeric(range.duration) && range.duration.value >= 0));
}

#ifdef AVFOUNDATION_HAVE_FFMPEG_MEDIA
static CMTime
GSAVTime(int64_t value, AVRational base)
{
  double seconds;

  if (value == AV_NOPTS_VALUE || base.den <= 0) return kCMTimeInvalid;
  seconds = value * av_q2d(base);
  if (value <= INT_MAX / MAX(base.num, 1)
    && value >= INT_MIN / MAX(base.num, 1))
    return CMTimeMake((int)(value * base.num), base.den);
  if (fabs(seconds) <= INT_MAX / 600.0)
    return CMTimeMakeWithSeconds(seconds, 600);
  return kCMTimeInvalid;
}

static int64_t
GSAVTicks(CMTime time, AVRational base)
{
  return av_rescale_q(time.value, (AVRational){1, time.timescale}, base);
}

typedef struct
{
  AVFrame *frame;
  AVPacket *packet;
  AVCodecParameters *parameters;
  AVRational timeBase;
} GSAVSampleStorage;

@interface GSAVSampleBuffer (Backend)

- (id) _initWithFrame: (AVFrame *)frame type: (NSString *)type
                time: (CMTime)time duration: (CMTime)duration;
- (id) _initWithPacket: (AVPacket *)packet
           parameters: (AVCodecParameters *)parameters
             timeBase: (AVRational)timeBase type: (NSString *)type;
- (GSAVSampleStorage *) _storage;

@end
#endif

@implementation GSAVSampleBuffer

#ifdef AVFOUNDATION_HAVE_FFMPEG_MEDIA
- (id) _initWithFrame: (AVFrame *)frame type: (NSString *)type
                time: (CMTime)time duration: (CMTime)duration
{
  GSAVSampleStorage *storage;

  self = [super init];
  storage = calloc(1, sizeof(*storage));
  if (self == nil || storage == NULL)
    {
      free(storage);
      av_frame_free(&frame);
      RELEASE(self);
      return nil;
    }
  storage->frame = frame;
  _storage = storage;
  ASSIGNCOPY(_mediaType, type);
  _presentationTime = time;
  _duration = duration;
  return self;
}

- (id) _initWithPacket: (AVPacket *)packet
           parameters: (AVCodecParameters *)parameters
             timeBase: (AVRational)timeBase type: (NSString *)type
{
  GSAVSampleStorage *storage;

  self = [self _initWithFrame: NULL type: type
    time: GSAVTime(packet->pts, timeBase)
    duration: GSAVTime(packet->duration, timeBase)];
  if (self == nil) return nil;
  storage = _storage;
  storage->packet = av_packet_clone(packet);
  storage->parameters = avcodec_parameters_alloc();
  storage->timeBase = timeBase;
  if (storage->packet == NULL || storage->parameters == NULL
    || avcodec_parameters_copy(storage->parameters, parameters) < 0)
    {
      RELEASE(self);
      return nil;
    }
  return self;
}

- (GSAVSampleStorage *) _storage
{
  return _storage;
}
#endif

+ (id) sampleBufferWithRGB24Data: (NSData *)data width: (int)width
                        height: (int)height
              presentationTime: (CMTime)time duration: (CMTime)duration
{
#ifdef AVFOUNDATION_HAVE_FFMPEG_MEDIA
  AVFrame *frame;
  int size;
  int row;

  if (width <= 0 || height <= 0 || !AVTimeIsNumeric(time)) return nil;
  size = av_image_get_buffer_size(AV_PIX_FMT_RGB24, width, height, 1);
  if (size < 0 || (NSUInteger)size != [data length]) return nil;
  frame = av_frame_alloc();
  if (frame == NULL) return nil;
  frame->format = AV_PIX_FMT_RGB24;
  frame->width = width;
  frame->height = height;
  if (av_frame_get_buffer(frame, 32) < 0)
    {
      av_frame_free(&frame);
      return nil;
    }
  for (row = 0; row < height; row++)
    memcpy(frame->data[0] + row * frame->linesize[0],
      (const uint8_t *)[data bytes] + row * width * 3, width * 3);
  return AUTORELEASE([[self alloc] _initWithFrame: frame type: AVMediaTypeVideo
    time: time duration: duration]);
#else
  return nil;
#endif
}

+ (id) sampleBufferWithFloatAudioData: (NSData *)data sampleRate: (int)sampleRate
                           channels: (int)channels
                   presentationTime: (CMTime)time
{
#ifdef AVFOUNDATION_HAVE_FFMPEG_MEDIA
  AVFrame *frame;
  NSUInteger count;

  if (sampleRate <= 0 || channels <= 0 || channels > 64
    || !AVTimeIsNumeric(time)
    || [data length] % (channels * sizeof(float)) != 0) return nil;
  count = [data length] / (channels * sizeof(float));
  if (count == 0 || count > INT_MAX) return nil;
  frame = av_frame_alloc();
  if (frame == NULL) return nil;
  frame->format = AV_SAMPLE_FMT_FLT;
  frame->sample_rate = sampleRate;
  frame->nb_samples = (int)count;
  av_channel_layout_default(&frame->ch_layout, channels);
  if (av_frame_get_buffer(frame, 0) < 0)
    {
      av_frame_free(&frame);
      return nil;
    }
  memcpy(frame->data[0], [data bytes], [data length]);
  return AUTORELEASE([[self alloc] _initWithFrame: frame type: AVMediaTypeAudio
    time: time duration: CMTimeMake((int)count, sampleRate)]);
#else
  return nil;
#endif
}

- (void) dealloc
{
#ifdef AVFOUNDATION_HAVE_FFMPEG_MEDIA
  GSAVSampleStorage *storage = _storage;

  if (storage != NULL)
    {
      av_frame_free(&storage->frame);
      av_packet_free(&storage->packet);
      avcodec_parameters_free(&storage->parameters);
      free(storage);
    }
#endif
  RELEASE(_mediaType);
  DEALLOC
}

- (id) copyWithZone: (NSZone *)zone
{
  return RETAIN(self);
}

- (NSString *) mediaType
{
  return _mediaType;
}

- (CMTime) presentationTimeStamp
{
  return _presentationTime;
}

- (CMTime) duration
{
  return _duration;
}

- (BOOL) isCompressed
{
#ifdef AVFOUNDATION_HAVE_FFMPEG_MEDIA
  return _storage != NULL && ((GSAVSampleStorage *)_storage)->packet != NULL;
#else
  return NO;
#endif
}

- (NSData *) data
{
#ifdef AVFOUNDATION_HAVE_FFMPEG_MEDIA
  GSAVSampleStorage *storage = _storage;
  AVFrame *frame;
  NSMutableData *data;
  int length;

  if (storage == NULL) return nil;
  if (storage->packet != NULL)
    return [NSData dataWithBytes: storage->packet->data
      length: storage->packet->size];
  frame = storage->frame;
  if (frame == NULL) return nil;
  if ([_mediaType isEqual: AVMediaTypeVideo])
    {
      length = av_image_get_buffer_size(frame->format, frame->width,
        frame->height, 1);
      if (length < 0) return nil;
      data = [NSMutableData dataWithLength: length];
      if (av_image_copy_to_buffer([data mutableBytes], length,
        (const uint8_t * const *)frame->data, frame->linesize, frame->format,
        frame->width, frame->height, 1) < 0) return nil;
      return data;
    }
  length = av_samples_get_buffer_size(NULL, frame->ch_layout.nb_channels,
    frame->nb_samples, frame->format, 1);
  if (length < 0 || av_sample_fmt_is_planar(frame->format)) return nil;
  return [NSData dataWithBytes: frame->data[0] length: length];
#else
  return nil;
#endif
}

- (int64_t) sampleReferenceByteOffset
{
#ifdef AVFOUNDATION_HAVE_FFMPEG_MEDIA
  GSAVSampleStorage *storage = _storage;
  if (storage && storage->packet) return storage->packet->pos;
#endif
  return -1;
}

- (NSString *) formatName
{
#ifdef AVFOUNDATION_HAVE_FFMPEG_MEDIA
  GSAVSampleStorage *storage = _storage;
  const char *name;

  if (storage == NULL) return nil;
  if (storage->packet != NULL)
    name = avcodec_get_name(storage->parameters->codec_id);
  else if (storage->frame == NULL) return nil;
  else if ([_mediaType isEqual: AVMediaTypeVideo])
    name = av_get_pix_fmt_name(storage->frame->format);
  else name = av_get_sample_fmt_name(storage->frame->format);
  return name == NULL ? nil : [NSString stringWithUTF8String: name];
#else
  return nil;
#endif
}

- (int) width
{
#ifdef AVFOUNDATION_HAVE_FFMPEG_MEDIA
  GSAVSampleStorage *s = _storage;

  return s == NULL ? 0 : (s->frame ? s->frame->width : s->parameters->width);
#else
  return 0;
#endif
}

- (int) height
{
#ifdef AVFOUNDATION_HAVE_FFMPEG_MEDIA
  GSAVSampleStorage *s = _storage;

  return s == NULL ? 0 : (s->frame ? s->frame->height : s->parameters->height);
#else
  return 0;
#endif
}

- (int) sampleRate
{
#ifdef AVFOUNDATION_HAVE_FFMPEG_MEDIA
  GSAVSampleStorage *s = _storage;

  return s == NULL ? 0 : (s->frame ? s->frame->sample_rate
    : s->parameters->sample_rate);
#else
  return 0;
#endif
}

- (int) channelCount
{
#ifdef AVFOUNDATION_HAVE_FFMPEG_MEDIA
  GSAVSampleStorage *s = _storage;

  return s == NULL ? 0 : (s->frame ? s->frame->ch_layout.nb_channels
    : s->parameters->ch_layout.nb_channels);
#else
  return 0;
#endif
}

- (NSInteger) numberOfSamples
{
#ifdef AVFOUNDATION_HAVE_FFMPEG_MEDIA
  GSAVSampleStorage *s = _storage;

  if (s == NULL) return 0;
  if ([_mediaType isEqual: AVMediaTypeVideo]) return 1;
  return s->frame == NULL ? 0 : s->frame->nb_samples;
#else
  return 0;
#endif
}

@end

#ifdef AVFOUNDATION_HAVE_FFMPEG_MEDIA
@implementation GSAVClosedCaptionDecoder

- (id) initWithSample: (GSAVSampleBuffer *)sample
{
  self = [super init];
  if (!self) return nil;
  GSAVSampleStorage *storage = [sample _storage];
  const AVCodec *codec = avcodec_find_decoder(AV_CODEC_ID_EIA_608);
  AVCodecContext *context = codec ? avcodec_alloc_context3(codec) : NULL;
  _context = context;
  if (context && storage && storage->parameters
      && avcodec_parameters_to_context(context, storage->parameters) >= 0)
    {
      context->pkt_timebase = storage->timeBase;
      if (avcodec_open2(context, codec, NULL) >= 0) return self;
    }
  RELEASE(self);
  return nil;
}

- (NSArray *) decodeSample: (GSAVSampleBuffer *)sample timeRange: (CMTimeRange *)range
{
  GSAVSampleStorage *storage = [sample _storage];
  AVSubtitle sub = {0};
  int got = 0;
  NSMutableArray *events = nil;
  if (!storage || !storage->packet) return nil;
  int result = avcodec_decode_subtitle2(_context, &sub, &got, storage->packet);
  // The packet closing a caption can arrive seconds after it was displayed.
  if (result >= 0 && got && sub.pts != AV_NOPTS_VALUE
      && sub.end_display_time > sub.start_display_time)
    {
      AVRational ms = {1, 1000};
      int64_t start = av_rescale_q(sub.pts, AV_TIME_BASE_Q, ms);
      *range = CMTimeRangeMake(GSAVTime(start + sub.start_display_time, ms),
        GSAVTime(sub.end_display_time - sub.start_display_time, ms));
      events = [NSMutableArray array];
      for (unsigned i = 0; i < sub.num_rects; i++)
        {
          const char *ass = sub.rects[i]->ass;
          NSString *event = ass ? [NSString stringWithUTF8String: ass] : nil;
          if (event) [events addObject: event];
        }
    }
  avsubtitle_free(&sub);
  return events;
}

- (void) dealloc
{
  AVCodecContext *context = _context;
  avcodec_free_context(&context);
  DEALLOC
}
@end

typedef struct
{
  AVFormatContext *format;
  AVCodecContext *codec;
  AVPacket *packet;
  AVFrame *frame;
  AVStream *stream;
  struct SwsContext *scaler;
  SwrContext *resampler;
  int outputRate;
  int channels;
  int64_t audioPTS;
  BOOL audioPTSSet;
  BOOL sentEOF;
  BOOL decodedEOF;
} GSAVDecoderState;

static AVFrame *
GSAVConvertAudio(GSAVDecoderState *s, AVFrame *frame, int rate, int channels,
  int *result)
{
  AVFrame *output;
  AVChannelLayout layout;
  int capacity;
  int count;

  if (s->resampler == NULL)
    {
      av_channel_layout_default(&layout, channels);
      *result = swr_alloc_set_opts2(&s->resampler, &layout, AV_SAMPLE_FMT_FLT,
        rate, &frame->ch_layout, frame->format, frame->sample_rate, 0, NULL);
      av_channel_layout_uninit(&layout);
      if (*result < 0 || (*result = swr_init(s->resampler)) < 0) return NULL;
      s->outputRate = rate;
      s->channels = channels;
    }
  capacity = swr_get_out_samples(s->resampler,
    frame == NULL ? 0 : frame->nb_samples);
  if (capacity <= 0) { *result = 0; return NULL; }
  output = av_frame_alloc();
  if (output == NULL) { *result = AVERROR(ENOMEM); return NULL; }
  output->format = AV_SAMPLE_FMT_FLT;
  output->sample_rate = s->outputRate;
  output->nb_samples = capacity;
  av_channel_layout_default(&output->ch_layout, s->channels);
  *result = av_frame_get_buffer(output, 0);
  if (*result >= 0)
    {
      count = swr_convert(s->resampler, output->data, capacity,
        frame == NULL ? NULL : (const uint8_t **)frame->extended_data,
        frame == NULL ? 0 : frame->nb_samples);
      if (count > 0)
        {
          output->nb_samples = count;
          *result = count;
          return output;
        }
      *result = count;
    }
  av_frame_free(&output);
  return NULL;
}
#endif

@implementation GSAVDecoder

- (id) initWithURL: (NSURL *)URL streamIndex: (int)index
          settings: (NSDictionary *)settings timeRange: (CMTimeRange)range
             error: (NSError **)error
{
  self = [super init];
  if (error != NULL) *error = nil;
#ifdef AVFOUNDATION_HAVE_FFMPEG_MEDIA
  GSAVDecoderState *s;
  const AVCodec *codec;
  int result;

  if (self == nil) return nil;
  s = calloc(1, sizeof(*s));
  _state = s;
  ASSIGNCOPY(_settings, settings);
  _range = range;
  if (s == NULL || ![URL isFileURL] || !GSAVValidateTimeRange(range))
    {
      result = AVERROR(EINVAL);
      goto failed;
    }
  if (settings == nil && (range.start.value != 0
    || !(range.duration.flags & kCMTimeFlags_Indefinite)))
    {
      if (error != NULL) *error = GSAVMediaError(
        @"Packet passthrough requires an untrimmed time range", 0);
      RELEASE(self);
      return nil;
    }
  result = avformat_open_input(&s->format,
    [[URL path] fileSystemRepresentation], NULL, NULL);
  if (result < 0) goto failed;
  result = avformat_find_stream_info(s->format, NULL);
  if (result < 0) goto failed;
  if (index < 0 || index >= (int)s->format->nb_streams)
    { result = AVERROR_STREAM_NOT_FOUND; goto failed; }
  s->stream = s->format->streams[index];
  s->packet = av_packet_alloc();
  s->frame = av_frame_alloc();
  if (s->packet == NULL || s->frame == NULL)
    { result = AVERROR(ENOMEM); goto failed; }
  if (settings != nil)
    {
      if (s->stream->codecpar->codec_type != AVMEDIA_TYPE_VIDEO
        && s->stream->codecpar->codec_type != AVMEDIA_TYPE_AUDIO)
        { result = AVERROR_DECODER_NOT_FOUND; goto failed; }
      codec = avcodec_find_decoder(s->stream->codecpar->codec_id);
      if (codec == NULL)
        { result = AVERROR_DECODER_NOT_FOUND; goto failed; }
      s->codec = avcodec_alloc_context3(codec);
      if (s->codec == NULL) { result = AVERROR(ENOMEM); goto failed; }
      result = avcodec_parameters_to_context(s->codec, s->stream->codecpar);
      if (result < 0) goto failed;
      s->codec->pkt_timebase = s->stream->time_base;
      result = avcodec_open2(s->codec, codec, NULL);
      if (result < 0) goto failed;
      if (range.start.value > 0)
        {
          result = av_seek_frame(s->format, index,
            GSAVTicks(range.start, s->stream->time_base), AVSEEK_FLAG_BACKWARD);
          if (result < 0) goto failed;
        }
    }
  return self;
failed:
  if (error != NULL) *error = GSAVMediaError(@"Cannot open media track", result);
#else
  if (error != NULL) *error = GSAVMediaError(@"FFmpeg media backend unavailable", 0);
#endif
  RELEASE(self);
  return nil;
}

- (void) dealloc
{
#ifdef AVFOUNDATION_HAVE_FFMPEG_MEDIA
  GSAVDecoderState *s = _state;

  if (s != NULL)
    {
      avcodec_free_context(&s->codec);
      avformat_close_input(&s->format);
      av_packet_free(&s->packet);
      av_frame_free(&s->frame);
      sws_freeContext(s->scaler);
      swr_free(&s->resampler);
      free(s);
    }
#endif
  RELEASE(_settings);
  DEALLOC
}

- (BOOL) atEnd
{
  return _atEnd;
}

- (GSAVSampleBuffer *) copyNextSampleWithError: (NSError **)error
{
  if (error != NULL) *error = nil;
  if (_atEnd) return nil;
#ifdef AVFOUNDATION_HAVE_FFMPEG_MEDIA
  GSAVDecoderState *s = _state;
  int result = 0;
  NSString *type;
  double start = CMTimeGetSeconds(_range.start);
  double end = (_range.duration.flags & kCMTimeFlags_Indefinite)
    ? INFINITY : start + CMTimeGetSeconds(_range.duration);

  if (s == NULL) return nil;
  type = s->stream->codecpar->codec_type == AVMEDIA_TYPE_VIDEO
    ? AVMediaTypeVideo : (s->stream->codecpar->codec_type == AVMEDIA_TYPE_AUDIO
      ? AVMediaTypeAudio : (s->stream->codecpar->codec_type == AVMEDIA_TYPE_SUBTITLE
        ? AVMediaTypeText : AVMediaTypeMetadata));
  for (;;)
    {
      AVFrame *converted = NULL;
      CMTime time = kCMTimeInvalid;
      CMTime duration = kCMTimeInvalid;
      if (_settings == nil)
        {
          av_packet_unref(s->packet);
          result = av_read_frame(s->format, s->packet);
          if (result < 0) break;
          if (s->packet->stream_index != s->stream->index) continue;
          return [[GSAVSampleBuffer alloc] _initWithPacket: s->packet
            parameters: s->stream->codecpar timeBase: s->stream->time_base
            type: type];
        }
      if (!s->decodedEOF)
        {
          result = avcodec_receive_frame(s->codec, s->frame);
          if (result == AVERROR(EAGAIN))
            {
              do
                {
                  av_packet_unref(s->packet);
                  result = av_read_frame(s->format, s->packet);
                }
              while (result >= 0
                && s->packet->stream_index != s->stream->index);
              if (result == AVERROR_EOF)
                {
                  if (s->sentEOF) break;
                  result = avcodec_send_packet(s->codec, NULL);
                  s->sentEOF = YES;
                }
              else if (result >= 0)
                result = avcodec_send_packet(s->codec, s->packet);
              if (result < 0) break;
              continue;
            }
          if (result == AVERROR_EOF) s->decodedEOF = YES;
          else if (result < 0) break;
        }
      if ([type isEqual: AVMediaTypeVideo])
        {
          int width;
          int height;
          enum AVPixelFormat pixelFormat;
          NSString *requested;
          AVRational rate;

          if (s->decodedEOF) { result = AVERROR_EOF; break; }
          time = GSAVTime(s->frame->best_effort_timestamp, s->stream->time_base);
          rate = av_guess_frame_rate(s->format, s->stream, s->frame);
          duration = rate.num > 0 ? CMTimeMake(rate.den, rate.num)
            : kCMTimeInvalid;
          requested = [_settings objectForKey: GSAVPixelFormatKey];
          if (requested != nil && ![requested isEqual: @"rgb24"]
            && ![requested isEqual: @"bgra"])
            { result = AVERROR(EINVAL); break; }
          pixelFormat = [requested isEqual: @"bgra"]
            ? AV_PIX_FMT_BGRA : AV_PIX_FMT_RGB24;
          width = [_settings objectForKey: AVVideoWidthKey] == nil
            ? s->frame->width : [[_settings objectForKey: AVVideoWidthKey] intValue];
          height = [_settings objectForKey: AVVideoHeightKey] == nil
            ? s->frame->height : [[_settings objectForKey: AVVideoHeightKey] intValue];
          if (width <= 0 || height <= 0)
            { result = AVERROR(EINVAL); break; }
          converted = av_frame_alloc();
          if (converted == NULL) { result = AVERROR(ENOMEM); break; }
          converted->format = pixelFormat;
          converted->width = width;
          converted->height = height;
          result = av_frame_get_buffer(converted, 32);
          if (result < 0) { av_frame_free(&converted); break; }
          s->scaler = sws_getCachedContext(s->scaler, s->frame->width,
            s->frame->height, s->frame->format, width, height, pixelFormat,
            SWS_BILINEAR, NULL, NULL, NULL);
          if (s->scaler == NULL)
            { av_frame_free(&converted); result = AVERROR(ENOMEM); break; }
          result = sws_scale(s->scaler,
            (const uint8_t * const *)s->frame->data, s->frame->linesize,
            0, s->frame->height, converted->data, converted->linesize);
          av_frame_unref(s->frame);
          if (result < 0) { av_frame_free(&converted); break; }
        }
      else
        {
          int rate;
          int channels;
          int offset;
          int count;
          int64_t samplePTS;
          int64_t first;
          int64_t last;

          if (s->decodedEOF && s->resampler == NULL)
            { result = AVERROR_EOF; break; }
          rate = s->decodedEOF ? s->outputRate
            : [[_settings objectForKey: AVSampleRateKey] intValue];
          channels = s->decodedEOF ? s->channels
            : [[_settings objectForKey: AVNumberOfChannelsKey] intValue];
          if (rate == 0) rate = s->frame->sample_rate;
          if (channels == 0) channels = s->frame->ch_layout.nb_channels;
          if (rate <= 0 || channels <= 0 || channels > 64)
            { result = AVERROR(EINVAL); break; }
          if (!s->audioPTSSet)
            {
              s->audioPTS = s->frame->best_effort_timestamp == AV_NOPTS_VALUE
                ? 0 : av_rescale_q(s->frame->best_effort_timestamp,
                  s->stream->time_base, (AVRational){1, rate});
              s->audioPTSSet = YES;
            }
          converted = GSAVConvertAudio(s, s->decodedEOF ? NULL : s->frame,
            rate, channels, &result);
          av_frame_unref(s->frame);
          if (result < 0) break;
          if (converted == NULL)
            {
              if (s->decodedEOF) { result = AVERROR_EOF; break; }
              continue;
            }
          samplePTS = s->audioPTS;
          time = GSAVTime(samplePTS, (AVRational){1, s->outputRate});
          s->audioPTS += converted->nb_samples;
          first = (int64_t)ceil((start - CMTimeGetSeconds(time)) * rate - 1e-7);
          last = isfinite(end)
            ? (int64_t)ceil((end - CMTimeGetSeconds(time)) * rate - 1e-7)
            : converted->nb_samples;
          offset = (int)MIN(MAX(first, 0), converted->nb_samples);
          count = (int)MAX(0, MIN(last, converted->nb_samples) - offset);
          if (count > 0 && offset > 0)
            memmove(converted->data[0],
              converted->data[0] + offset * channels * sizeof(float),
              count * channels * sizeof(float));
          converted->nb_samples = count;
          time = GSAVTime(samplePTS + offset, (AVRational){1, rate});
          duration = CMTimeMake(count, rate);
          if (count == 0)
            {
              BOOL finished = CMTimeGetSeconds(time) >= end;
              av_frame_free(&converted);
              if (finished) { result = AVERROR_EOF; break; }
              continue;
            }
        }
      if (!AVTimeIsNumeric(time))
        { av_frame_free(&converted); result = AVERROR_INVALIDDATA; break; }
      if (CMTimeGetSeconds(time) >= end)
        { av_frame_free(&converted); result = AVERROR_EOF; break; }
      if (CMTimeGetSeconds(time) + 1e-9 < start)
        { av_frame_free(&converted); continue; }
      return [[GSAVSampleBuffer alloc] _initWithFrame: converted
        type: type time: time duration: duration];
    }
  _atEnd = YES;
  if (result != AVERROR_EOF && error != NULL)
    *error = GSAVMediaError(@"Media decoding failed", result);
#else
  if (error != NULL) *error = GSAVMediaError(@"FFmpeg media backend unavailable", 0);
#endif
  return nil;
}

@end

#ifdef AVFOUNDATION_HAVE_FFMPEG_MEDIA
typedef struct
{
  AVStream *stream;
  AVCodecContext *codec;
  struct SwsContext *scaler;
  SwrContext *resampler;
  AVAudioFifo *fifo;
  int sourceRate;
  int sourceChannels;
  int sourceFormat;
  int64_t nextAudioPTS;
  int64_t lastVideoPTS;
  double audioInputEnd;
  BOOL audioStarted;
  BOOL ready;
} GSAVWriterStream;

typedef struct
{
  AVFormatContext *format;
  GSAVWriterStream *streams;
  NSUInteger count;
  BOOL headerWritten;
  BOOL finished;
} GSAVWriterState;

static const char *
GSAVMuxerName(NSString *fileType)
{
  if ([fileType isEqual: AVFileTypeMPEG4]) return "mp4";
  if ([fileType isEqual: AVFileTypeQuickTimeMovie]) return "mov";
  if ([fileType isEqual: AVFileTypeAppleM4A]) return "ipod";
  if ([fileType isEqual: AVFileTypeWAVE]) return "wav";
  if ([fileType isEqual: GSAVFileTypeMatroska]) return "matroska";
  if ([fileType isEqual: GSAVFileTypeMPEGTS]) return "mpegts";
  return NULL;
}

static enum AVCodecID
GSAVEncoderID(NSString *type, NSDictionary *settings)
{
  NSString *name;
  unsigned int format;

  if ([type isEqual: AVMediaTypeVideo])
    {
      name = [settings objectForKey: AVVideoCodecKey];
      if ([name isEqual: AVVideoCodecTypeH264]) return AV_CODEC_ID_H264;
      if ([name isEqual: AVVideoCodecTypeHEVC]) return AV_CODEC_ID_HEVC;
      if ([name isEqual: AVVideoCodecTypeJPEG]) return AV_CODEC_ID_MJPEG;
      if ([name isEqual: GSAVVideoCodecMPEG4]) return AV_CODEC_ID_MPEG4;
      if ([name isEqual: GSAVVideoCodecFFV1]) return AV_CODEC_ID_FFV1;
    }
  else if ([type isEqual: AVMediaTypeAudio])
    {
      name = [settings objectForKey: GSAVAudioCodecKey];
      format = [[settings objectForKey: AVFormatIDKey] unsignedIntValue];
      if ([name isEqual: @"aac"] || format == 0x61616320)
        return AV_CODEC_ID_AAC;
      if ([name isEqual: @"alac"] || format == 0x616c6163)
        return AV_CODEC_ID_ALAC;
      if ([name isEqual: @"flac"]) return AV_CODEC_ID_FLAC;
      if ([name isEqual: @"pcm_f32le"]) return AV_CODEC_ID_PCM_F32LE;
      if ([name isEqual: @"pcm_s16le"]) return AV_CODEC_ID_PCM_S16LE;
      if (format == 0x6c70636d)
        return [[settings objectForKey: AVLinearPCMIsFloatKey] boolValue]
          ? AV_CODEC_ID_PCM_F32LE : AV_CODEC_ID_PCM_S16LE;
    }
  return AV_CODEC_ID_NONE;
}

static int
GSAVChooseFormat(const AVCodec *codec, BOOL video)
{
  const void *formats = NULL;
#if LIBAVCODEC_VERSION_MAJOR >= 61
  avcodec_get_supported_config(NULL, codec, video ? AV_CODEC_CONFIG_PIX_FORMAT
    : AV_CODEC_CONFIG_SAMPLE_FORMAT, 0, &formats, NULL);
#else
  formats = video ? (const void *)codec->pix_fmts
    : (const void *)codec->sample_fmts;
#endif
  if (video)
    {
      const enum AVPixelFormat *p = formats;
      if (p == NULL) return AV_PIX_FMT_YUV420P;
      while (*p != AV_PIX_FMT_NONE)
        {
          if (*p == AV_PIX_FMT_YUV420P) return *p;
          p++;
        }
      return *(const enum AVPixelFormat *)formats;
    }
  return formats == NULL ? AV_SAMPLE_FMT_FLTP
    : *(const enum AVSampleFormat *)formats;
}

static int
GSAVWriteEncoded(GSAVWriterState *s, GSAVWriterStream *track, AVFrame *frame)
{
  AVPacket *packet;
  int result;

  result = avcodec_send_frame(track->codec, frame);
  if (result < 0) return result;
  packet = av_packet_alloc();
  if (packet == NULL) return AVERROR(ENOMEM);
  while ((result = avcodec_receive_packet(track->codec, packet)) >= 0)
    {
      if (packet->duration <= 0
        && track->codec->codec_type == AVMEDIA_TYPE_VIDEO)
        packet->duration = av_rescale_q(1,
          av_inv_q(track->codec->framerate), track->codec->time_base);
      av_packet_rescale_ts(packet, track->codec->time_base,
        track->stream->time_base);
      packet->stream_index = track->stream->index;
      result = av_interleaved_write_frame(s->format, packet);
      av_packet_unref(packet);
      if (result < 0) break;
    }
  av_packet_free(&packet);
  return result == AVERROR(EAGAIN) || result == AVERROR_EOF ? 0 : result;
}

static int
GSAVDrainAudio(GSAVWriterState *s, GSAVWriterStream *track, BOOL final)
{
  int available;
  int count;
  int actual;
  int result;
  AVFrame *frame;

  while ((available = av_audio_fifo_size(track->fifo)) > 0)
    {
      count = track->codec->frame_size;
      if (count == 0) count = MIN(available, 4096);
      if (available < count && !final) return 0;
      actual = MIN(available, count);
      if (final && (track->codec->codec->capabilities
        & AV_CODEC_CAP_SMALL_LAST_FRAME)) count = actual;
      frame = av_frame_alloc();
      if (frame == NULL) return AVERROR(ENOMEM);
      frame->format = track->codec->sample_fmt;
      frame->sample_rate = track->codec->sample_rate;
      frame->nb_samples = count;
      av_channel_layout_copy(&frame->ch_layout, &track->codec->ch_layout);
      frame->pts = track->nextAudioPTS;
      result = av_frame_get_buffer(frame, 0);
      if (result >= 0)
        {
          av_samples_set_silence(frame->extended_data, 0, count,
            frame->ch_layout.nb_channels, frame->format);
          result = av_audio_fifo_read(track->fifo,
            (void **)frame->extended_data, actual);
          if (result >= 0) result = GSAVWriteEncoded(s, track, frame);
        }
      av_frame_free(&frame);
      if (result < 0) return result;
      track->nextAudioPTS += count;
    }
  return 0;
}

static int
GSAVResampleToFIFO(GSAVWriterStream *track, AVFrame *source)
{
  AVFrame *converted;
  int capacity;
  int result;

  capacity = swr_get_out_samples(track->resampler,
    source == NULL ? 0 : source->nb_samples);
  if (capacity <= 0) return 0;
  converted = av_frame_alloc();
  if (converted == NULL) return AVERROR(ENOMEM);
  converted->format = track->codec->sample_fmt;
  converted->sample_rate = track->codec->sample_rate;
  converted->nb_samples = capacity;
  av_channel_layout_copy(&converted->ch_layout, &track->codec->ch_layout);
  result = av_frame_get_buffer(converted, 0);
  if (result >= 0)
    result = swr_convert(track->resampler, converted->extended_data, capacity,
      source == NULL ? NULL : (const uint8_t **)source->extended_data,
      source == NULL ? 0 : source->nb_samples);
  if (result > 0)
    {
      int count = result;
      result = av_audio_fifo_realloc(track->fifo,
        av_audio_fifo_size(track->fifo) + count);
      if (result >= 0)
        result = av_audio_fifo_write(track->fifo,
          (void **)converted->extended_data, count);
    }
  av_frame_free(&converted);
  return result;
}

static int
GSAVWriteSample(GSAVWriterState *s, NSUInteger index,
  GSAVSampleBuffer *sample, CMTime sessionStart)
{
  GSAVWriterStream *track = &s->streams[index];
  GSAVSampleStorage *storage = [sample _storage];
  AVFrame *source;
  AVFrame *frame;
  int result;
  int64_t pts;
  double seconds;

  if (!AVTimeIsNumeric([sample presentationTimeStamp]))
    return AVERROR(EINVAL);
  seconds = CMTimeGetSeconds([sample presentationTimeStamp])
    - CMTimeGetSeconds(sessionStart);
  if (seconds < -0.000001) return AVERROR(EINVAL);
  if (track->codec == NULL)
    {
      AVPacket *packet;
      int64_t offset;

      if (storage->packet == NULL) return AVERROR(EINVAL);
      packet = av_packet_clone(storage->packet);
      if (packet == NULL) return AVERROR(ENOMEM);
      offset = GSAVTicks(sessionStart, storage->timeBase);
      if (packet->pts != AV_NOPTS_VALUE) packet->pts -= offset;
      if (packet->dts != AV_NOPTS_VALUE) packet->dts -= offset;
      av_packet_rescale_ts(packet, storage->timeBase, track->stream->time_base);
      packet->stream_index = track->stream->index;
      result = av_interleaved_write_frame(s->format, packet);
      av_packet_free(&packet);
      return result;
    }
  source = storage->frame;
  if (source == NULL) return AVERROR(EINVAL);
  pts = GSAVTicks([sample presentationTimeStamp], track->codec->time_base)
    - GSAVTicks(sessionStart, track->codec->time_base);
  if (track->codec->codec_type == AVMEDIA_TYPE_VIDEO)
    {
      if (pts <= track->lastVideoPTS) return AVERROR(EINVAL);
      frame = av_frame_alloc();
      if (frame == NULL) return AVERROR(ENOMEM);
      frame->format = track->codec->pix_fmt;
      frame->width = track->codec->width;
      frame->height = track->codec->height;
      frame->pts = pts;
#if LIBAVUTIL_VERSION_MAJOR >= 58
      frame->duration = AVTimeIsNumeric([sample duration])
        ? GSAVTicks([sample duration], track->codec->time_base)
        : av_rescale_q(1, av_inv_q(track->codec->framerate),
            track->codec->time_base);
#endif
      result = av_frame_get_buffer(frame, 32);
      if (result >= 0)
        {
          track->scaler = sws_getCachedContext(track->scaler, source->width,
            source->height, source->format, frame->width, frame->height,
            frame->format, SWS_BILINEAR, NULL, NULL, NULL);
          result = track->scaler == NULL ? AVERROR(ENOMEM)
            : sws_scale(track->scaler,
              (const uint8_t * const *)source->data, source->linesize, 0,
              source->height, frame->data, frame->linesize);
          if (result >= 0) result = GSAVWriteEncoded(s, track, frame);
        }
      av_frame_free(&frame);
      if (result >= 0) track->lastVideoPTS = pts;
      return result;
    }
  if (!track->audioStarted)
    {
      track->sourceRate = source->sample_rate;
      track->sourceChannels = source->ch_layout.nb_channels;
      track->sourceFormat = source->format;
      track->nextAudioPTS = pts;
      result = swr_alloc_set_opts2(&track->resampler,
        &track->codec->ch_layout, track->codec->sample_fmt,
        track->codec->sample_rate, &source->ch_layout, source->format,
        source->sample_rate, 0, NULL);
      if (result < 0 || (result = swr_init(track->resampler)) < 0) return result;
      track->audioStarted = YES;
    }
  else if (source->sample_rate != track->sourceRate
    || source->ch_layout.nb_channels != track->sourceChannels
    || source->format != track->sourceFormat
    || fabs(seconds - track->audioInputEnd) > 2.0 / source->sample_rate)
    return AVERROR(EINVAL);
  track->audioInputEnd = seconds + (double)source->nb_samples / source->sample_rate;
  result = GSAVResampleToFIFO(track, source);
  return result < 0 ? result : GSAVDrainAudio(s, track, NO);
}
#endif

@implementation GSAVMuxer

- (id) initWithURL: (NSURL *)URL fileType: (NSString *)fileType
      mediaTypes: (NSArray *)mediaTypes settings: (NSArray *)settings
           error: (NSError **)error
{
  self = [super init];
  if (error != NULL) *error = nil;
#ifdef AVFOUNDATION_HAVE_FFMPEG_MEDIA
  GSAVWriterState *s;
  const char *formatName;
  NSUInteger i;
  int result = AVERROR(EINVAL);
  char *template;
  int fd;

  if (self == nil) return nil;
  s = calloc(1, sizeof(*s));
  _state = s;
  ASSIGNCOPY(_destination, URL);
  _pending = [[NSMutableArray alloc] init];
  _sessionStart = kCMTimeZero;
  formatName = GSAVMuxerName(fileType);
  if (s == NULL || ![URL isFileURL] || formatName == NULL
    || [mediaTypes count] == 0 || [mediaTypes count] != [settings count])
    goto failed;
  if ([[NSFileManager defaultManager] fileExistsAtPath: [URL path]])
    { result = AVERROR(EEXIST); goto failed; }
  result = avformat_alloc_output_context2(&s->format, NULL, formatName, NULL);
  if (result < 0) goto failed;
  s->count = [mediaTypes count];
  s->streams = calloc(s->count, sizeof(*s->streams));
  if (s->streams == NULL) { result = AVERROR(ENOMEM); goto failed; }
  for (i = 0; i < s->count; i++)
    {
      GSAVWriterStream *track = &s->streams[i];
      NSString *type = [mediaTypes objectAtIndex: i];
      id value = [settings objectAtIndex: i];
      NSDictionary *options = value == [NSNull null] ? nil : value;
      const AVCodec *codec;
      NSDictionary *compression;
      enum AVCodecID codecID;
      BOOL video = [type isEqual: AVMediaTypeVideo];
      BOOL audio = [type isEqual: AVMediaTypeAudio];

      track->lastVideoPTS = INT64_MIN;
      track->stream = avformat_new_stream(s->format, NULL);
      if (track->stream == NULL) { result = AVERROR(ENOMEM); goto failed; }
      if ([type isEqual: AVMediaTypeMetadata])
        {
          if (strcmp(formatName, "mpegts") != 0
            || ![[options objectForKey: GSAVMetadataFormatKey] isEqual: @"id3"])
            { result = AVERROR(EINVAL); goto failed; }
          track->stream->codecpar->codec_type = AVMEDIA_TYPE_DATA;
          track->stream->codecpar->codec_id = AV_CODEC_ID_TIMED_ID3;
          track->stream->time_base = (AVRational){1, 90000};
          track->ready = YES;
          continue;
        }
      if (!video && !audio) { result = AVERROR(EINVAL); goto failed; }
      if (options == nil) continue;
      codecID = GSAVEncoderID(type, options);
      codec = avcodec_find_encoder(codecID);
      if (codec == NULL) { result = AVERROR_ENCODER_NOT_FOUND; goto failed; }
      track->codec = avcodec_alloc_context3(codec);
      if (track->codec == NULL) { result = AVERROR(ENOMEM); goto failed; }
      if (s->format->oformat->flags & AVFMT_GLOBALHEADER)
        track->codec->flags |= AV_CODEC_FLAG_GLOBAL_HEADER;
      if (video)
        {
          int fps;
          compression = [options objectForKey: AVVideoCompressionPropertiesKey];
          fps = [[compression objectForKey: AVVideoExpectedSourceFrameRateKey]
            intValue];
          if (fps == 0) fps = 30;
          track->codec->width = [[options objectForKey: AVVideoWidthKey] intValue];
          track->codec->height = [[options objectForKey: AVVideoHeightKey] intValue];
          if (fps < 1 || fps > 240 || track->codec->width <= 0
            || track->codec->height <= 0)
            { result = AVERROR(EINVAL); goto failed; }
          track->codec->pix_fmt = GSAVChooseFormat(codec, YES);
          track->codec->time_base = (AVRational){1, 60000};
          track->codec->framerate = (AVRational){fps, 1};
          track->codec->bit_rate = [[compression objectForKey:
            AVVideoAverageBitRateKey] longLongValue];
          if (track->codec->bit_rate <= 0) track->codec->bit_rate = 2000000;
          track->codec->gop_size = fps;
          track->codec->max_b_frames = codecID == AV_CODEC_ID_MPEG4 ? 2 : 0;
#ifdef AV_CODEC_FLAG_FRAME_DURATION
          track->codec->flags |= AV_CODEC_FLAG_FRAME_DURATION;
#endif
        }
      else
        {
          int channels = [[options objectForKey: AVNumberOfChannelsKey] intValue];
          track->codec->sample_rate = [[options objectForKey: AVSampleRateKey]
            intValue];
          if (channels <= 0 || channels > 8 || track->codec->sample_rate <= 0)
            { result = AVERROR(EINVAL); goto failed; }
          av_channel_layout_default(&track->codec->ch_layout, channels);
          track->codec->sample_fmt = GSAVChooseFormat(codec, NO);
          track->codec->time_base = (AVRational){1, track->codec->sample_rate};
          track->codec->bit_rate = [[options objectForKey: AVEncoderBitRateKey]
            longLongValue];
          if (track->codec->bit_rate <= 0) track->codec->bit_rate = 128000;
          track->fifo = av_audio_fifo_alloc(track->codec->sample_fmt,
            channels, 1024);
          if (track->fifo == NULL) { result = AVERROR(ENOMEM); goto failed; }
        }
      result = avcodec_open2(track->codec, codec, NULL);
      if (result < 0) goto failed;
      result = avcodec_parameters_from_context(track->stream->codecpar,
        track->codec);
      if (result < 0) goto failed;
      track->stream->time_base = track->codec->time_base;
      track->ready = YES;
    }
  template = strdup([[[[URL path] stringByDeletingLastPathComponent]
    stringByAppendingPathComponent: @".gsav-XXXXXX"] fileSystemRepresentation]);
  if (template == NULL) { result = AVERROR(ENOMEM); goto failed; }
  fd = mkstemp(template);
  if (fd < 0) { result = AVERROR(errno); free(template); goto failed; }
  close(fd);
  ASSIGNCOPY(_temporaryPath, [NSString stringWithUTF8String: template]);
  free(template);
  result = avio_open(&s->format->pb, [_temporaryPath fileSystemRepresentation],
    AVIO_FLAG_WRITE);
  if (result < 0) goto failed;
  /* Keep caller timestamps, including timed-ID3 events, without muxer offset. */
  s->format->avoid_negative_ts = AVFMT_AVOID_NEG_TS_DISABLED;
  return self;
failed:
  if (error != NULL) *error = GSAVMediaError(@"Cannot configure media writer", result);
#else
  if (error != NULL) *error = GSAVMediaError(@"FFmpeg media backend unavailable", 0);
#endif
  RELEASE(self);
  return nil;
}

- (void) dealloc
{
#ifdef AVFOUNDATION_HAVE_FFMPEG_MEDIA
  GSAVWriterState *s = _state;
  NSUInteger i;

  if (s != NULL)
    {
      if (s->streams != NULL)
        for (i = 0; i < s->count; i++)
          {
            avcodec_free_context(&s->streams[i].codec);
            sws_freeContext(s->streams[i].scaler);
            swr_free(&s->streams[i].resampler);
            av_audio_fifo_free(s->streams[i].fifo);
          }
      if (s->format != NULL)
        {
          avio_closep(&s->format->pb);
          avformat_free_context(s->format);
        }
      free(s->streams);
      free(s);
    }
#endif
  if (_temporaryPath != nil)
    [[NSFileManager defaultManager] removeItemAtPath: _temporaryPath error: NULL];
  RELEASE(_temporaryPath);
  RELEASE(_destination);
  RELEASE(_pending);
  DEALLOC
}

- (void) setSessionStart: (CMTime)time
{
  _sessionStart = time;
}

- (BOOL) canAcceptInput: (NSUInteger)index
{
#ifdef AVFOUNDATION_HAVE_FFMPEG_MEDIA
  GSAVWriterState *s = _state;

  return s != NULL && !s->finished && index < s->count
    && (s->headerWritten || [_pending count] < 256
      || !s->streams[index].ready);
#else
  return NO;
#endif
}

- (BOOL) appendSample: (GSAVSampleBuffer *)sample input: (NSUInteger)index
               error: (NSError **)error
{
  if (error != NULL) *error = nil;
#ifdef AVFOUNDATION_HAVE_FFMPEG_MEDIA
  GSAVWriterState *s = _state;
  GSAVSampleStorage *storage = [sample _storage];
  GSAVWriterStream *track;
  NSUInteger i;
  BOOL ready = YES;
  int result = AVERROR(EINVAL);

  if (s == NULL || s->finished || index >= s->count || storage == NULL)
    goto failed;
  track = &s->streams[index];
  if (!track->ready)
    {
      if (storage->packet == NULL) goto failed;
      result = avcodec_parameters_copy(track->stream->codecpar,
        storage->parameters);
      if (result < 0) goto failed;
      track->stream->codecpar->codec_tag = 0;
      track->stream->time_base = storage->timeBase;
      track->ready = YES;
    }
  if (!s->headerWritten)
    {
      for (i = 0; i < s->count; i++) ready = ready && s->streams[i].ready;
      if (!ready)
        {
          if ([_pending count] >= 256)
            {
              return NO;
            }
          [_pending addObject: [NSArray arrayWithObjects:
            [NSNumber numberWithUnsignedInteger: index], sample, nil]];
          return YES;
        }
      result = avformat_write_header(s->format, NULL);
      if (result < 0) goto failed;
      s->headerWritten = YES;
      for (i = 0; i < [_pending count]; i++)
        {
          NSArray *entry = [_pending objectAtIndex: i];
          result = GSAVWriteSample(s, [[entry objectAtIndex: 0] unsignedIntegerValue],
            [entry objectAtIndex: 1], _sessionStart);
          if (result < 0) goto failed;
        }
      [_pending removeAllObjects];
    }
  result = GSAVWriteSample(s, index, sample, _sessionStart);
  if (result >= 0) return YES;
failed:
  if (error != NULL) *error = GSAVMediaError(@"Cannot append media sample", result);
#else
  if (error != NULL) *error = GSAVMediaError(@"FFmpeg media backend unavailable", 0);
#endif
  return NO;
}

- (BOOL) finishWithError: (NSError **)error
{
  if (error != NULL) *error = nil;
#ifdef AVFOUNDATION_HAVE_FFMPEG_MEDIA
  GSAVWriterState *s = _state;
  NSUInteger i;
  int result = AVERROR(EINVAL);

  if (s == NULL || s->finished) goto failed;
  if (!s->headerWritten)
    {
      for (i = 0; i < s->count; i++)
        if (!s->streams[i].ready) goto failed;
      result = avformat_write_header(s->format, NULL);
      if (result < 0) goto failed;
      s->headerWritten = YES;
    }
  for (i = 0; i < s->count; i++)
    {
      GSAVWriterStream *track = &s->streams[i];
      if (track->codec == NULL) continue;
      if (track->resampler != NULL)
        {
          do { result = GSAVResampleToFIFO(track, NULL); }
          while (result > 0);
          if (result < 0) goto failed;
        }
      if (track->fifo != NULL)
        {
          result = GSAVDrainAudio(s, track, YES);
          if (result < 0) goto failed;
        }
      result = GSAVWriteEncoded(s, track, NULL);
      if (result < 0) goto failed;
    }
  result = av_write_trailer(s->format);
  if (result < 0) goto failed;
  result = avio_closep(&s->format->pb);
  if (result < 0) goto failed;
  /* link is atomic and refuses an existing destination, unlike rename. */
  if (link([_temporaryPath fileSystemRepresentation],
    [[_destination path] fileSystemRepresentation]) != 0)
    { result = AVERROR(errno); goto failed; }
  unlink([_temporaryPath fileSystemRepresentation]);
  DESTROY(_temporaryPath);
  s->finished = YES;
  return YES;
failed:
  if (error != NULL) *error = GSAVMediaError(@"Cannot finish media writer", result);
#else
  if (error != NULL) *error = GSAVMediaError(@"FFmpeg media backend unavailable", 0);
#endif
  return NO;
}

@end

GSAVSampleBuffer *
GSAVCreateID3Sample(NSData *data, CMTime time)
{
#ifdef AVFOUNDATION_HAVE_FFMPEG_MEDIA
  AVPacket *packet;
  AVCodecParameters *parameters;
  GSAVSampleBuffer *sample = nil;

  if ([data length] > INT_MAX || !AVTimeIsNumeric(time)) return nil;
  packet = av_packet_alloc();
  parameters = avcodec_parameters_alloc();
  if (packet != NULL && parameters != NULL
    && av_new_packet(packet, (int)[data length]) >= 0)
    {
      memcpy(packet->data, [data bytes], [data length]);
      packet->pts = packet->dts = time.value;
      packet->duration = 0;
      parameters->codec_type = AVMEDIA_TYPE_DATA;
      parameters->codec_id = AV_CODEC_ID_TIMED_ID3;
      sample = [[GSAVSampleBuffer alloc] _initWithPacket: packet
        parameters: parameters timeBase: (AVRational){1, time.timescale}
        type: AVMediaTypeMetadata];
    }
  av_packet_free(&packet);
  avcodec_parameters_free(&parameters);
  return sample;
#else
  return nil;
#endif
}
