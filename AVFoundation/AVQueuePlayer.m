/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVQueuePlayer.h>
#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVQueuePlayer

+ (id) queuePlayerWithItems: (NSArray *)items
{
  return AUTORELEASE([[self alloc] initWithItems: items]);
}

- (id) init
{
  return [self initWithItems: [NSArray array]];
}

- (id) initWithPlayerItem: (AVPlayerItem *)item
{
  return [self initWithItems: item == nil ? [NSArray array]
    : [NSArray arrayWithObject: item]];
}

- (id) initWithItems: (NSArray *)items
{
  self = [super initWithPlayerItem: nil];
  if (self != nil)
    {
      _queueItems = [[NSMutableArray alloc] init];
      for (AVPlayerItem *item in items)
        {
          [self insertItem: item afterItem: [_queueItems lastObject]];
        }
      _actionAtItemEnd = AVPlayerActionAtItemEndAdvance;
      [[NSNotificationCenter defaultCenter] addObserver: self
        selector: @selector(_itemEnded:)
        name: @"AVPlayerItemDidPlayToEndTimeNotification" object: nil];
    }
  return self;
}

- (void) dealloc
{
  [[NSNotificationCenter defaultCenter] removeObserver: self];
  RELEASE(_queueItems);
  DEALLOC
}

- (NSArray *) items
{
  return AUTORELEASE([_queueItems copy]);
}

- (BOOL) canInsertItem: (AVPlayerItem *)item
               afterItem: (AVPlayerItem *)afterItem
{
  return [item isKindOfClass: [AVPlayerItem class]]
    && ![_queueItems containsObject: item]
    && (afterItem == nil || [_queueItems containsObject: afterItem]);
}

- (void) insertItem: (AVPlayerItem *)item afterItem: (AVPlayerItem *)afterItem
{
  NSUInteger index;

  if (![self canInsertItem: item afterItem: afterItem])
    {
      [NSException raise: NSInvalidArgumentException
                  format: @"Invalid or duplicate queue item"];
    }
  index = afterItem == nil ? [_queueItems count]
    : [_queueItems indexOfObjectIdenticalTo: afterItem] + 1;
  [_queueItems insertObject: item atIndex: index];
  if (_currentItem == nil)
    {
      [super replaceCurrentItemWithPlayerItem: [_queueItems objectAtIndex: 0]];
    }
}

- (void) removeItem: (AVPlayerItem *)item
{
  if (item == _currentItem)
    {
      [self advanceToNextItem];
    }
  else
    {
      [_queueItems removeObjectIdenticalTo: item];
    }
}

- (void) removeAllItems
{
  [_queueItems removeAllObjects];
  [super replaceCurrentItemWithPlayerItem: nil];
}

- (void) advanceToNextItem
{
  float rate;

  rate = _rate;
  if ([_queueItems count] != 0)
    {
      [_queueItems removeObjectAtIndex: 0];
    }
  [super replaceCurrentItemWithPlayerItem: [_queueItems count] == 0
    ? nil : [_queueItems objectAtIndex: 0]];
  _currentTime = kCMTimeZero;
  [self setRate: rate];
}

- (void) replaceCurrentItemWithPlayerItem: (AVPlayerItem *)item
{
  if (_queueItems == nil)
    {
      [super replaceCurrentItemWithPlayerItem: item];
      return;
    }
  RETAIN(item);
  [self removeAllItems];
  if (item != nil)
    {
      [self insertItem: item afterItem: nil];
    }
  RELEASE(item);
}

- (void) _itemEnded: (NSNotification *)notification
{
  if ([notification object] == _currentItem)
    {
      if (_actionAtItemEnd == AVPlayerActionAtItemEndAdvance)
        {
          [self advanceToNextItem];
        }
      else if (_actionAtItemEnd == AVPlayerActionAtItemEndPause)
        {
          [self pause];
        }
    }
}

@end

#endif
