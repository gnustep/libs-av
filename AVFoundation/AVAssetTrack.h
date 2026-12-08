/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVAssetTrack_h_GNUSTEP_INCLUDE
#define _AVAssetTrack_h_GNUSTEP_INCLUDE

#import <Foundation/NSObject.h>
#import <Foundation/NSString.h>
#import <AVFoundation/AVTime.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@interface AVAssetTrack : NSObject
{
  NSString *_mediaType;
  int _trackID;
  CMTimeScale _naturalTimeScale;
  CMTime _timeRangeStart;
  CMTime _timeRangeDuration;
}

/**
 * Initializes a track with <var>mediaType</var>, <var>trackID</var>, and
 * <var>naturalTimeScale</var> time units per second.
 */
- (id) initWithMediaType: (NSString *)mediaType
                 trackID: (int)trackID
         naturalTimeScale: (CMTimeScale)naturalTimeScale;

/**
 * Returns the media type identifier, such as AVMediaTypeAudio.
 */
- (NSString *) mediaType;

/**
 * Returns the identifier of the media track.
 */
- (int) trackID;

/**
 * Returns the number of time units per second used by the track.
 */
- (CMTimeScale) naturalTimeScale;

@end

#endif

#endif
