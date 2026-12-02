# Kodi iPadOS / Swift Playgrounds — engineering handoff

Last updated: 2026-12-02. Status: **experimental, not yet runnable or build-validated**.

## Goals and constraints

Embed the existing Kodi iOS engine and original GUI in an iPad Swift Playgrounds app, not a Swift rewrite of Kodi. The target device is an ARM64 iPad Pro. Preserve upstream playback, library, skins and touch handling where possible. The R730 is strictly a file server: direct SMB reads of existing DVD, BD and UHD ISO images; no server-side processing, transcoding, mandatory remuxing, temporary extraction or modification of source media. Kodi must not require a separate HTPC to be running for playback. Hardware decoding and HDR are goals, not validated features.

## Repository and history

- Upstream: https://github.com/xbmc/xbmc
- Fork: https://github.com/candoo32-glitch/kodi-ipados
- Working branch: `ipados-playgrounds`
- Base: Piers, `cbe6334ad59832ad2eecdb07906763cd16691509` (2026-11-29); this is the branch snapshot, not a verified RC2 tag.
- Initial implementation: [082e76a8](https://github.com/candoo32-glitch/kodi-ipados/commit/082e76a8e919e6cf8a3afb31c5a06d79d0261dd8).
- Master and Piers remain unchanged by this project.

## Architecture

SwiftUI @main / WindowGroup -> UIViewControllerRepresentable -> public Objective-C KodiPlaygroundsHost -> XBMCController -> IOSEAGLView -> existing Kodi C++ application loop, playback, GUI and library.

GitHub macOS runner builds the C/C++ dependencies and Kodi framework; the iPad compiles the small Swift host and links the precompiled binary. The goal is to avoid rebuilding Kodi on every Swift iteration. No native codec implementation was replaced.

## Initial implementation: file inventory

| Path | Change |
| --- | --- |
| `xbmc/platform/darwin/ios/XBMCController.h` | Embedded-mode state and initializer declarations |
| `xbmc/platform/darwin/ios/XBMCController.mm` | Embedded initializer avoids creating a separate UIWindow; starts engine once on viewDidAppear; uses host view safe area; skips legacy external-screen rotation logic in embedded mode |
| `xbmc/platform/darwin/ios/IOSEAGLView.mm` | Suppresses exit(0) in embedded mode; stock app behavior retained |
| `CMakeLists.txt` | Opt-in ENABLE_PLAYGROUNDS_FRAMEWORK and KodiPlaygrounds dynamic framework target linked to existing Kodi dependency graph |
| `xbmc/platform/darwin/ios/PlaygroundsBridge/KodiPlaygrounds.h` | Public Objective-C interface returning UIViewController |
| `xbmc/platform/darwin/ios/PlaygroundsBridge/KodiPlaygrounds.mm` | Main-thread singleton controller factory, AVAudioSession playback setup |
| `tools/playgrounds/Kodi.swiftpm/Package.swift` | Experimental AppleProductTypes iPad app manifest, local-network capability, local XCFramework binary target |
| `tools/playgrounds/Kodi.swiftpm/Sources/KodiApp.swift` | Minimal SwiftUI host wrapping native controller |
| `.github/workflows/ipados-playgrounds.yml` | macos-15 ARM64 dependency build, CMake/Xcode framework build, XCFramework and ZIP packaging |
| `tools/playgrounds/README.md` | Project documentation (this file) |

## Build and artifacts

Enable Actions on the fork if required. Open [Actions](https://github.com/candoo32-glitch/kodi-ipados/actions), select **Experimental iPadOS Kodi framework**, and dispatch against the working branch. The workflow also triggers on relevant pushes, including this README.

The workflow uses `tools/depends/bootstrap`, `./configure --host=aarch64-apple-darwin --with-platform=ios --enable-debug=no`, and make, then generates an Xcode project with ENABLE_PLAYGROUNDS_FRAMEWORK=ON and builds the KodiPlaygrounds target with signing disabled. It attempts to package the device-only framework with xcodebuild -create-xcframework, alongside the Swift package.

Expected artifacts (not confirmed to exist): Kodi-Playgrounds-experimental containing Kodi-Playgrounds-experimental.zip; framework-build-log containing framework-build.log when generated. Download/extract the ZIP and open Kodi.swiftpm in Swift Playgrounds only once the required binary exists. Signing and embedding must still be validated.

First workflow [46997741367](https://github.com/candoo32-glitch/kodi-ipados/actions/runs/46997741367), job 143881643513, was queued at last inspection on 2026-12-02. No completed compilation or device tests were observed. Check actual run status rather than relying on this historical snapshot.

## Known blockers and next engineering steps

1. Obtain a stock Piers iOS build baseline using the available SDK and modern Xcode; upstream docs reference older tooling. Diagnose the first failed CI step before changing unrelated components. Verify framework target links all internal libraries, exports a usable module, and includes appropriate headers, architectures and dependent dylibs. Check that the device SDK guard accepts the generated CMake configuration.
2. Validate the AppleProductTypes manifest and local binary target in actual Swift Playgrounds. The manifest is a prototype, not confirmed compatible. Check whether dynamic frameworks and required signing are supported in this environment.
3. Package Kodi system files, skins, add-ons, shared libraries and other required assets. The initial workflow does NOT stage them. Review stock iOS packaging and special:// path initialization, adapt SwiftPM resource bundle paths, and ensure writable userdata persists. A linked framework alone cannot start Kodi successfully.
4. Complete lifecycle forwarding (scene active/background, screen notifications, audio interruptions). Verify thread ownership, layout/resizing, singleton lifetime and safe shutdown. Embedded Quit does not terminate the host; the Kodi engine is not safe to restart in-process yet. Relaunch the host process. Do not claim that suppressing exit alone solves cleanup.
5. Preserve the existing OpenGL ES 2 renderer initially. Inspected iOS code uses an RGBA8 drawable and contains a 1080p framebuffer cap in its screen sizing logic; check actual behavior. HDR / 10-bit presentation is unverified. A future Metal/EDR path may be needed, separately from decoder support.
6. Verify playback and network access locally. Keep server credentials out of commits and diagnostic logs. No secrets or media should be stored in this public fork.

## Regression checklist (all pending)

- [ ] Stock Kodi iOS build succeeds on CI.
- [ ] Experimental framework links and packages successfully.
- [ ] Swift Playgrounds imports binary and compiles the host on physical iPad.
- [ ] Kodi engine initializes; system resources and Estuary load.
- [ ] Landscape UI, touch input, safe areas, background/foreground and persistent settings work.
- [ ] Direct SMB connection and library browsing work without an HTPC or media service.
- [ ] DVD ISO, conventional Blu-ray ISO and UHD ISO open and play directly.
- [ ] Johnny Mnemonic (BD): H.264 or source codec, audio, chapters, seek.
- [ ] Blade Runner 2049 (UHD): HEVC Main10, HDR metadata and actual presentation.
- [ ] Gemini Man (UHD): 4K/59.94 fps playback and dropped-frame checks.
- [ ] Audio selection, lossless audio decoding, subtitles, seamless branching and resume.
- [ ] Confirm no transcoding, temporary extraction, or writes to source media.
- [ ] Confirm repeat launch, shutdown, memory and thermal behavior.

## Maintenance

Keep changes on the working branch and use small traceable commits. Record build IDs, toolchain versions, failure logs, fixes, and physical-device results here as development proceeds. Avoid marking features complete without evidence. Keep upstream GPL notices and review license and signing implications before distributing binaries.
