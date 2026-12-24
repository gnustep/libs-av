/* Copyright (C) 2022-2026 Free Software Foundation, Inc.

   SPDX-License-Identifier: LGPL-2.0-or-later

   Author: Gregory John Casamento <greg.casamento@gmail.com>

   This file is part of GNUstep.
*/

#ifndef _AVContentKeyReportGroup_h_GNUSTEP_INCLUDE
#define _AVContentKeyReportGroup_h_GNUSTEP_INCLUDE

#import <Foundation/Foundation.h>

#if OS_API_VERSION(MAC_OS_X_VERSION_10_0, GS_API_LATEST)
@class AVContentKeyRequest;

@interface AVContentKeyReportGroup : NSObject
{
  NSMutableArray *_requests;
}

- (id) init;

- (void) addContentKeyRequest: (AVContentKeyRequest *)request;

- (NSArray *) contentKeyRequests;

- (void) expire;
@end
#endif
#endif
