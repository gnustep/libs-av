/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVAssetWriterInputMetadataAdaptor.h>
#import <AVFoundation/AVMetadataItem.h>
#import "GSAVAssetIOPrivate.h"
#include <string.h>

/* ID3v2.4 uses seven bits per byte for both tag and frame sizes. */
static void
GSAVAppendID3Size(NSMutableData *data, NSUInteger length)
{
  unsigned char bytes[4];

  bytes[0] = (length >> 21) & 0x7f;
  bytes[1] = (length >> 14) & 0x7f;
  bytes[2] = (length >> 7) & 0x7f;
  bytes[3] = length & 0x7f;
  [data appendBytes: bytes length: 4];
}

static NSString *
GSAVID3Key(AVMetadataItem *item)
{
  NSString *key = [item key];
  NSDictionary *mapping;

  if (![key isKindOfClass: [NSString class]]) return nil;
  if ([[item keySpace] isEqual: AVMetadataKeySpaceID3]) return key;
  if (![[item keySpace] isEqual: AVMetadataKeySpaceCommon]) return nil;
  mapping = [NSDictionary dictionaryWithObjectsAndKeys:
    @"TIT2", AVMetadataCommonKeyTitle, @"TPE1", AVMetadataCommonKeyArtist,
    @"TALB", AVMetadataCommonKeyAlbumName, @"TCOM", AVMetadataCommonKeyComposer,
    @"TCON", AVMetadataCommonKeyGenre, @"TRCK", AVMetadataCommonKeyTrackNumber,
    @"TDRC", AVMetadataCommonKeyCreationDate, @"TSSE", AVMetadataCommonKeySoftware,
    nil];
  return [mapping objectForKey: key];
}

static NSData *
GSAVSerializeID3(NSArray *items)
{
  NSMutableData *frames = [NSMutableData data];
  NSMutableData *tag;
  NSEnumerator *enumerator = [items objectEnumerator];
  id item;
  const unsigned char zero[2] = { 0, 0 };
  const unsigned char encoding = 3;

  if ([items count] == 0) return nil;
  while ((item = [enumerator nextObject]) != nil)
    {
      NSString *key;
      NSString *frameID;
      NSString *description = nil;
      NSMutableData *payload = [NSMutableData data];
      NSData *value;
      NSData *identifier;
      NSUInteger i;

      if (![item isKindOfClass: [AVMetadataItem class]]) return nil;
      key = GSAVID3Key(item);
      if (key == nil) return nil;
      frameID = key;
      if ([key hasPrefix: @"PRIV:"] || [key hasPrefix: @"TXXX:"])
        {
          frameID = [key substringToIndex: 4];
          description = [key substringFromIndex: 5];
        }
      identifier = [frameID dataUsingEncoding: NSASCIIStringEncoding];
      if ([identifier length] != 4) return nil;
      for (i = 0; i < 4; i++)
        {
          unsigned char c = ((const unsigned char *)[identifier bytes])[i];
          if (!((c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9'))) return nil;
        }
      if ([frameID isEqual: @"PRIV"])
        {
          NSData *owner = [description dataUsingEncoding: NSUTF8StringEncoding];
          if ([owner length] == 0 || memchr([owner bytes], 0, [owner length])
            || ![[item value] isKindOfClass: [NSData class]]) return nil;
          [payload appendData: owner];
          [payload appendBytes: zero length: 1];
          [payload appendData: [item value]];
        }
      else if ([frameID hasPrefix: @"T"])
        {
          if (![[item value] isKindOfClass: [NSString class]]) return nil;
          value = [[item value] dataUsingEncoding: NSUTF8StringEncoding];
          if (value == nil || memchr([value bytes], 0, [value length])) return nil;
          [payload appendBytes: &encoding length: 1];
          if ([frameID isEqual: @"TXXX"])
            {
              NSData *name = [(description == nil ? @"" : description)
                dataUsingEncoding: NSUTF8StringEncoding];
              if (name == nil || memchr([name bytes], 0, [name length])) return nil;
              [payload appendData: name];
              [payload appendBytes: zero length: 1];
            }
          [payload appendData: value];
        }
      else return nil;
      if ([payload length] > 16 * 1024 * 1024
        || [frames length] + [payload length] + 10 > 16 * 1024 * 1024) return nil;
      [frames appendData: identifier];
      GSAVAppendID3Size(frames, [payload length]);
      [frames appendBytes: zero length: 2];
      [frames appendData: payload];
    }
  tag = [NSMutableData dataWithBytes: "ID3\4\0\0" length: 6];
  GSAVAppendID3Size(tag, [frames length]);
  [tag appendData: frames];
  return tag;
}

@implementation AVAssetWriterInputMetadataAdaptor

+ (id) assetWriterInputMetadataAdaptorWithAssetWriterInput:
  (AVAssetWriterInput *)input
{
  return AUTORELEASE([[self alloc] initWithAssetWriterInput: input]);
}

- (id) initWithAssetWriterInput: (AVAssetWriterInput *)input
{
  self = [super init];
  if (self != nil)
    {
      if (![[input mediaType] isEqual: AVMediaTypeMetadata]
        || ![[[input outputSettings] objectForKey: GSAVMetadataFormatKey]
          isEqual: @"id3"])
        { RELEASE(self); return nil; }
      ASSIGN(_assetWriterInput, input);
      _lastTime = kCMTimeInvalid;
    }
  return self;
}

- (void) dealloc
{
  RELEASE(_assetWriterInput);
  DEALLOC
}

- (AVAssetWriterInput *) assetWriterInput
{
  return _assetWriterInput;
}

- (BOOL) appendTimedMetadataGroup: (AVTimedMetadataGroup *)group
{
  @synchronized (self)
    {
      CMTimeRange range;
      NSData *data;
      GSAVSampleBuffer *sample;
      BOOL result;

      if (![_assetWriterInput isReadyForMoreMediaData]) return NO;
      if (![group isKindOfClass: [AVTimedMetadataGroup class]])
        return [_assetWriterInput _failWithError:
          GSAVMediaError(@"A timed metadata group is required", 0)];
      range = [group timeRange];
      if (!GSAVValidateTimeRange(range) || !AVTimeIsNumeric(range.duration)
        || range.duration.value != 0)
        return [_assetWriterInput _failWithError: GSAVMediaError(
          @"MPEG-TS ID3 supports finite timestamps and zero-duration events", 0)];
      if (AVTimeIsNumeric(_lastTime)
        && CMTimeGetSeconds(range.start) < CMTimeGetSeconds(_lastTime))
        return [_assetWriterInput _failWithError:
          GSAVMediaError(@"Metadata timestamps must not decrease", 0)];
      data = GSAVSerializeID3([group items]);
      if (data == nil)
        return [_assetWriterInput _failWithError: GSAVMediaError(
          @"Unsupported ID3 schema, value, key space, or metadata size", 0)];
      sample = GSAVCreateID3Sample(data, range.start);
      if (sample == nil)
        return [_assetWriterInput _failWithError:
          GSAVMediaError(@"Cannot allocate timed metadata sample", 0)];
      result = [_assetWriterInput appendSampleBuffer: sample];
      RELEASE(sample);
      if (result) _lastTime = range.start;
      return result;
    }
}

@end
