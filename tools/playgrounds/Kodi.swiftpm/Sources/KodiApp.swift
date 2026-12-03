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
        guard let runtimeRoot = Bundle.module.resourceURL?.appendingPathComponent("KodiRuntime") else {
            fatalError("Kodi runtime resources are missing from this app package")
        }
        let appHome = runtimeRoot.appendingPathComponent("AppData/AppHome")
        runtimeRoot.path.withCString { runtimePath in
            setenv("PYTHONHOME", runtimePath, 1)
            setenv("PYTHONPATH", runtimePath, 1)
        }
        appHome.path.withCString { appHomePath in
            setenv("KODI_HOME", appHomePath, 1)
            setenv("KODI_BIN_HOME", appHomePath, 1)
        }
        KodiPlaygroundsHost.makeController()
    }

    func updateUIViewController(_ controller: UIViewController, context: Context) {}
}
