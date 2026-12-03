// swift-tools-version: 5.9
import PackageDescription
import AppleProductTypes
let package = Package(
    name: "KodiPlaygrounds",
    platforms: [.iOS("17.0")],
    products: [
        .iOSApplication(name: "Kodi", targets: ["AppModule"],
            bundleIdentifier: "org.xbmc.kodi.playgrounds.host",
            teamIdentifier: "",
            displayVersion: "0.1", bundleVersion: "1",
            appIcon: .placeholder(icon: .play),
            accentColor: .presetColor(.blue),
            supportedDeviceFamilies: [.pad],
            supportedInterfaceOrientations: [.landscapeLeft, .landscapeRight],
            capabilities: [.localNetwork(purposeString: "Connect to your local media server.")])
    ],
    targets: [
        .binaryTarget(name: "KodiPlaygrounds", path: "KodiPlaygrounds.xcframework"),
        .executableTarget(
            name: "AppModule",
            dependencies: ["KodiPlaygrounds"],
            path: "Sources",
            resources: [.copy("KodiRuntime")]
        )
    ]
)
