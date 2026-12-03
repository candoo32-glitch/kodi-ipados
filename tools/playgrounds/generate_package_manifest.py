#!/usr/bin/env python3
"""Add generated Kodi runtime XCFrameworks to a Swift Playgrounds package."""

from pathlib import Path
import sys


def swift_string(value: str) -> str:
    return '"' + value.replace("\\", "\\\\").replace('"', '\\"') + '"'


def main() -> None:
    if len(sys.argv) != 2:
        raise SystemExit("usage: generate_package_manifest.py <Kodi.swiftpm directory>")

    package_root = Path(sys.argv[1]).resolve()
    primary = package_root / "KodiPlaygrounds.xcframework"
    if not primary.is_dir():
        raise SystemExit(f"Missing host framework: {primary}")

    runtime_frameworks = sorted(package_root.glob("*.xcframework"))
    runtime_frameworks = [path for path in runtime_frameworks if path != primary]
    if not runtime_frameworks:
        raise SystemExit("Kodi produced no runtime frameworks; refusing an incomplete app")

    targets = [path.name.removesuffix(".xcframework") for path in runtime_frameworks]
    if len(targets) != len(set(targets)):
        raise SystemExit("Kodi produced duplicate framework names; cannot create unique Swift targets")
    target_declarations = [
        '        .binaryTarget(name: "KodiPlaygrounds", path: "KodiPlaygrounds.xcframework"),'
    ]
    target_declarations.extend(
        f'        .binaryTarget(name: {swift_string(name)}, path: "{name}.xcframework"),'
        for name in targets
    )
    dependencies = ["KodiPlaygrounds", *targets]
    dependency_list = ", ".join(swift_string(name) for name in dependencies)

    manifest = f'''// swift-tools-version: 5.9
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
{chr(10).join(target_declarations)}
        .executableTarget(
            name: "AppModule",
            dependencies: [{dependency_list}],
            path: "Sources",
            resources: [.copy("KodiRuntime")]
        )
    ]
)
'''
    (package_root / "Package.swift").write_text(manifest, encoding="utf-8")
    print(f"Generated Package.swift with {1 + len(targets)} binary frameworks")


if __name__ == "__main__":
    main()
