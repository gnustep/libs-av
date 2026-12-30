/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#import <AVFoundation/AVPlayerItemRenderedLegibleOutput.h>
#import <AVFoundation/AVRenderedCaptionImage.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)

@implementation AVPlayerItemRenderedLegibleOutput

- (AVRenderedCaptionImage *) captionAtTime: (CMTime)time
{
  NSString *text = [[self stringsAtTime: time] componentsJoinedByString: @"\n"];
  return [text length] ? AUTORELEASE([[AVRenderedCaptionImage alloc]
                           initWithText: text
                              timeRange: CMTimeRangeMake(time, CMTimeMake(1, 30))])
                       : nil;
}

@end
#endif
