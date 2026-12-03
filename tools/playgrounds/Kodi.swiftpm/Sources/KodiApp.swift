// SPDX-License-Identifier: GPL-2.0-or-later
import SwiftUI
import UIKit
import Darwin
import KodiPlaygrounds

@main
struct KodiApp: App {
    @UIApplicationDelegateAdaptor(KodiLifecycleDelegate.self) private var lifecycleDelegate

    var body: some Scene {
        WindowGroup {
            KodiView().ignoresSafeArea().persistentSystemOverlays(.hidden)
        }
    }
}

final class KodiLifecycleDelegate: NSObject, UIApplicationDelegate {
    func applicationWillResignActive(_ application: UIApplication) {
        KodiPlaygroundsHost.applicationWillResignActive()
    }

    func applicationDidBecomeActive(_ application: UIApplication) {
        KodiPlaygroundsHost.applicationDidBecomeActive()
    }

    func applicationDidEnterBackground(_ application: UIApplication) {
        KodiPlaygroundsHost.applicationDidEnterBackground()
    }

    func applicationWillTerminate(_ application: UIApplication) {
        KodiPlaygroundsHost.applicationWillTerminate()
    }
}

struct KodiView: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> UIViewController {
        guard let resourceRoot = Bundle.module.resourceURL?.appendingPathComponent("KodiAppHome") else {
            fatalError("Kodi runtime resources are missing from this app package")
        }
        resourceRoot.path.withCString { path in
            setenv("KODI_HOME", path, 1)
            setenv("KODI_BIN_HOME", path, 1)
        }
        KodiPlaygroundsHost.makeController()
    }

    func updateUIViewController(_ controller: UIViewController, context: Context) {}
}
