# Experimental Kodi Swift Playgrounds integration

This branch is based on Piers. It attempts to embed Kodi's existing iOS UI and engine
in a SwiftUI host without rewriting codecs or changing the media server.

## Status
Uncompiled prototype. The framework link graph, AppleProductTypes manifest, local
XCFramework support, resource paths, dependent dynamic frameworks, code signing,
application lifecycle, resize, audio and direct SMB/ISO playback must be tested.
The host currently starts the singleton controller after its view appears.
Quit is terminal for the engine: restart the host process, not the controller.

## Build
Enable Actions on the fork and run Experimental iPadOS Kodi framework on
ipados-playgrounds. The workflow attempts to build a device-only XCFramework
and package the Swift playground. The source-only playground cannot build until
the binary exists.

## Remaining required work
Kodi expects its system files, skins, add-ons and dependencies in its normal
application bundle layout. This first commit does not yet stage those resources
or adapt special:// paths for SwiftPM resource bundles; a successful framework
build alone does not establish Kodi startup. Inspect the stock iOS app packaging
and linked dylibs, then stage the required resources and adapt runtime paths.
Forward scene lifecycle and screen events once engine readiness can be safely
observed. Verify full-screen landscape on a physical iPad first. No transcoding,
server changes or modification of original media is intended.
