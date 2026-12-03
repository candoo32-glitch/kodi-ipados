# Kodi iPadOS / Swift Playgrounds — engineering handoff

Last updated: 2026-12-03. Status: **experimental; framework build and on-device run pending**.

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
| `tools/playgrounds/Kodi.swiftpm/Package.swift` | Starter AppleProductTypes iPad app manifest; CI generates binary targets for the host and Kodi runtime frameworks |
| `tools/playgrounds/Kodi.swiftpm/Sources/KodiApp.swift` | SwiftUI host wraps the native controller, configures Kodi/Python resource roots, and forwards app lifecycle events |
| `tools/playgrounds/Kodi.swiftpm/Sources/KodiRuntime` | Generated package resources contain Kodi's `AppData/AppHome` tree and matching Python runtime |
| `tools/playgrounds/generate_package_manifest.py` | Generates package binary targets matching Kodi's XCFramework names |
| `.github/workflows/ipados-playgrounds.yml` | macos-15 Intel dependency, iOS app/add-on, host framework builds, and Playgrounds package assembly |
| `tools/playgrounds/README.md` | Project documentation (this file) |

## Build and artifacts

Enable Actions on the fork if required. Open [Actions](https://github.com/candoo32-glitch/kodi-ipados/actions), select **Experimental iPadOS Kodi framework**, and dispatch against the working branch. The workflow also triggers on relevant pushes, including this README.

The workflow uses `tools/depends/bootstrap`, `./configure --host=aarch64-apple-darwin --with-platform=ios --enable-debug=no`, and make. CMake then generates an Xcode project using the absolute iPhoneOS SDK path and arm64 architecture, enables Kodi's iOS add-on build for `vfs.smb`, and builds both Kodi's native iOS app target and the experimental framework. Kodi's own post-build packagers stage the system assets, Python runtime, and dynamic add-on/dependency frameworks. CI copies the app data into the Swift package resources and packages every generated framework as an XCFramework binary target. The host sets `KODI_HOME`, `KODI_BIN_HOME`, `PYTHONHOME`, and `PYTHONPATH` before starting Kodi.

The latest run, [47107650800](https://github.com/candoo32-glitch/kodi-ipados/actions/runs/47107650800), completed iOS dependency compilation and CMake project generation. Its Kodi app build was still compiling when the 180-minute job limit canceled it; no compiler error was recorded and no app artifact was produced. The CMake device-SDK check now accepts Xcode's `iPhoneOS` capitalization, and the workflow timeout is raised to 360 minutes for the full native build and package assembly.

Expected artifacts (not confirmed to exist): Kodi-Playgrounds-experimental containing Kodi-Playgrounds-experimental.zip; framework-build-log containing framework-build.log when generated. Download/extract the ZIP and open Kodi.swiftpm in Swift Playgrounds only once the required binary exists. Signing and embedding must still be validated.

First workflow [46997741367](https://github.com/candoo32-glitch/kodi-ipados/actions/runs/46997741367), job 143881643513, was queued at last inspection on 2026-12-02. No completed compilation or device tests were observed. Check actual run status rather than relying on this historical snapshot.

## Known blockers and next engineering steps

1. Complete the CI build. Verify the framework links its internal libraries, exports a usable module, and packages with the expected arm64 device architecture, runtime frameworks, and SMB add-on. The first dependency build completed; project generation then failed because CMake treated the literal `iphoneos` sysroot as a relative path. The workflow now passes Xcode's absolute device SDK path and retains CMake probe logs.
2. Validate the AppleProductTypes manifest and local binary target in Swift Playgrounds on the iPad. Confirm the device can sign/embed the dynamic framework and load the generated resource bundle.
3. Confirm Kodi discovers all system files, skins, add-ons, Python, and shared libraries from the Swift package resources and that writable userdata persists across relaunches.
4. Lifecycle callbacks are forwarded for active, background, and termination events. Verify thread ownership, safe-area/rotation, audio interruptions, singleton lifetime, and safe shutdown. Embedded Quit does not terminate the host; Kodi is not safe to restart in-process yet. Relaunch the host process after Quit.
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
