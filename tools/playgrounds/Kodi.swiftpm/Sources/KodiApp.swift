// SPDX-License-Identifier: GPL-2.0-or-later
import SwiftUI
import UIKit
import KodiPlaygrounds

@main
struct KodiApp: App {
    var body: some Scene {
        WindowGroup {
            KodiView().ignoresSafeArea().persistentSystemOverlays(.hidden)
        }
    }
}

struct KodiView: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> UIViewController {
        KodiPlaygroundsHost.makeController()
    }

    func updateUIViewController(_ controller: UIViewController, context: Context) {}
}
