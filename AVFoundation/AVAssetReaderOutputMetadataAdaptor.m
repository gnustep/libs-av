/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVAssetReaderOutputMetadataAdaptor.h>
#import <AVFoundation/AVAssetReaderOutput.h>
#import <AVFoundation/AVMutableMetadataItem.h>
#import <AVFoundation/AVTimedMetadataGroup.h>
#import <AVFoundation/GSAVSampleBuffer.h>
#import <AVFoundation/AVMediaFormat.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)
static NSUInteger
GSAVTagSize(const unsigned char *b)
{
  if ((b[0] | b[1] | b[2] | b[3]) & 128)
    return NSUIntegerMax;
  return (b[0] << 21) | (b[1] << 14) | (b[2] << 7) | b[3];
}

@implementation AVAssetReaderOutputMetadataAdaptor
@synthesize assetReaderOutput = _assetReaderOutput;

+ (id) assetReaderOutputMetadataAdaptorWithAssetReaderOutput:
  (AVAssetReaderOutput *)output
{
  return AUTORELEASE([[self alloc] initWithAssetReaderOutput: output]);
}

- (id) initWithAssetReaderOutput: (AVAssetReaderOutput *)output
{
  if ((self = [super init]))
    {
      if (![[output mediaType] isEqual: AVMediaTypeMetadata])
        {
          RELEASE(self);
          return nil;
        }
      ASSIGN(_assetReaderOutput, output);
    }
  return self;
}

- (AVTimedMetadataGroup *) nextTimedMetadataGroup
{
  GSAVSampleBuffer *sample
    = AUTORELEASE([_assetReaderOutput copyNextSampleBuffer]);
  if (!sample)
    return nil;
  NSData *data = [sample data];
  const unsigned char *bytes = [data bytes];
  NSUInteger length = [data length];
  NSMutableArray *items = [NSMutableArray array];
  if (length < 10 || memcmp(bytes, "ID3", 3) || bytes[3] != 4 || bytes[5] != 0)
    return nil;
  NSUInteger size = GSAVTagSize(bytes + 6);
  if (size > length - 10)
    return nil;
  for (NSUInteger i = 10; i + 10 <= size + 10 && bytes[i];)
    {
      NSString *key
        = AUTORELEASE([[NSString alloc] initWithBytes: bytes + i
                                               length: 4
                                             encoding: NSASCIIStringEncoding]);
      NSUInteger count = GSAVTagSize(bytes + i + 4);
      i += 10;
      if (!key || count > size + 10 - i)
        return nil;
      id value = [data subdataWithRange: NSMakeRange(i, count)];
      if ([key hasPrefix: @"T"] && count && bytes[i] == 3)
        value
          = AUTORELEASE([[NSString alloc] initWithBytes: bytes + i + 1
                                                 length: count - 1
                                               encoding: NSUTF8StringEncoding]);
      /* Match the writer's owner-qualified private and user text keys. */
      if ([key isEqual: @"PRIV"] || [key isEqual: @"TXXX"])
        {
          BOOL text = [key isEqual: @"TXXX"];
          NSUInteger skip = text ? 1 : 0;
          if (count <= skip || (text && bytes[i] != 3)) return nil;
          const unsigned char *start = bytes + i + skip;
          const unsigned char *zero = memchr(start, 0, count - skip);
          if (!zero) return nil;
          NSString *owner = AUTORELEASE([[NSString alloc]
            initWithBytes: start length: zero - start encoding: NSUTF8StringEncoding]);
          if (!owner) return nil;
          key = [NSString stringWithFormat: @"%@:%@", key, owner];
          NSUInteger remaining = bytes + i + count - zero - 1;
          value = text ? AUTORELEASE([[NSString alloc] initWithBytes: zero + 1
            length: remaining encoding: NSUTF8StringEncoding])
            : [NSData dataWithBytes: zero + 1 length: remaining];
        }
      if (!value)
        return nil;
      AVMutableMetadataItem *item = AUTORELEASE([AVMutableMetadataItem new]);
      [item setKeySpace: AVMetadataKeySpaceID3];
      [item setKey: key];
      [item setValue: value];
      [items addObject: item];
      i += count;
    }
  return AUTORELEASE([[AVTimedMetadataGroup alloc]
    initWithItems: items
        timeRange: CMTimeRangeMake([sample presentationTimeStamp], kCMTimeZero)]);
}

- (void) dealloc
{
  RELEASE(_assetReaderOutput);
  DEALLOC
}

@end
#endif
