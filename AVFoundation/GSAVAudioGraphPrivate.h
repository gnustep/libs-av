/* SPDX-License-Identifier: LGPL-2.0-or-later */
#import <AVFoundation/AVAudioEngine.h>

@interface AVAudioNode (GSAVProcessing)
- (BOOL) _isSource;
- (AVAudioFormat *) _sourceFormat;
- (BOOL) _prepareProcessing: (AVAudioFormat *)format;
- (void) _releaseProcessing;
- (OSStatus) _process: (AVAudioPCMBuffer *)buffer
               atTime: (const AudioTimeStamp *)time;
@end
