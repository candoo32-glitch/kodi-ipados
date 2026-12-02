// SPDX-License-Identifier: GPL-2.0-or-later
#import "KodiPlaygrounds.h"
#import "platform/darwin/ios/XBMCController.h"
#import <AVFoundation/AVAudioSession.h>
@implementation KodiPlaygroundsHost
+ (UIViewController *)makeController
{
  NSAssert(NSThread.isMainThread, @"Kodi must be hosted on the main thread");
  static XBMCController *controller;
  static dispatch_once_t once;
  dispatch_once(&once, ^{
    [AVAudioSession.sharedInstance setCategory:AVAudioSessionCategoryPlayback error:nil];
    [AVAudioSession.sharedInstance setActive:YES error:nil];
    controller = [[XBMCController alloc] initForPlaygrounds];
    // Keep the singleton alive for the lifetime of this process.
  });
  return controller;
}
@end
