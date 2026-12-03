// SPDX-License-Identifier: GPL-2.0-or-later
#import <UIKit/UIKit.h>
NS_ASSUME_NONNULL_BEGIN
@interface KodiPlaygroundsHost : NSObject
+ (UIViewController *)makeController NS_SWIFT_NAME(makeController());
+ (void)applicationWillResignActive NS_SWIFT_NAME(applicationWillResignActive());
+ (void)applicationDidBecomeActive NS_SWIFT_NAME(applicationDidBecomeActive());
+ (void)applicationDidEnterBackground NS_SWIFT_NAME(applicationDidEnterBackground());
+ (void)applicationWillTerminate NS_SWIFT_NAME(applicationWillTerminate());
@end
NS_ASSUME_NONNULL_END
