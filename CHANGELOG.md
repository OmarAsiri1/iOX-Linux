# Changelog

All notable changes to iOX are documented here.

## 0.1.0 - 2026-12-02

First sideloadable iOX release.

### App

- Added the iOX home dashboard and VM management flow.
- Added Ubuntu, Debian, and Arch Linux ARM install choices.
- Added configurable VM disk size and memory limits.
- Added desktop, serial TTY, split-view, and immersive display modes.
- Added VM export/import using portable `.iox` archives.
- Added screenshots, log export, persistent crash logs, and memory reporting.
- Added external-display support with the iPhone or iPad as a pointer surface.

### Touch and input

- Added **Direct touch** mode for tablet-style Linux input.
- Added **Trackpad** mode for pointer movement and external displays.
- Added a direct UIKit touch path so taps and drags remain functional when
  SwiftUI overlays or gesture arbitration are present.
- Added optional first-boot Linux touch-driver installation using libinput,
  evdev, and the X11 libinput driver.
- Added a TTY-only install option that boots to the text console without
  starting iOX's graphical desktop service.
- Added keyboard input, hardware-key forwarding, pointer buttons, scrolling,
  and the display key bar.

### JIT and packaging

- Embedded the helper as `iOXJITHelper.appex` at the correct app-extension
  location.
- Added helper signing and provisioning support for sideload workflows.
- Removed macOS AppleDouble files from IPA creation and signing so iOS cannot
  mistake `._iOXJITHelper.appex` for another extension.
- Added iOX-specific build, signing, installation, and project documentation.

### Visual identity

- Added a custom iOX app icon with default, dark, and monochrome/clear
  appearances.
- Added iOX-specific app icon assets and refreshed the asset catalog.
- Uses SF Symbols throughout the app for system-consistent controls and status
  indicators.

### Verification

- Device-target Xcode build succeeded with the iOS SDK.
- Release IPA ZIP integrity verified.
- IPA verified to contain `Payload/iOX.app/PlugIns/iOXJITHelper.appex`.
- IPA verified to contain zero AppleDouble or `.DS_Store` entries.

## 1.0.0 - Unreleased

### Added

- Home dashboard with VM count, live status, and a faster Add VM action.
- Optional background Hyprland preparation for Arch Linux installs.
- Immersive full-screen Linux display mode.
- Three-finger quick controls for desktop, TTY, split view, keyboard, and stop.
- Built-in desktop + serial TTY split view.
- Portable, versioned `.iox` VM export and import.
- Home card action for exporting a VM and Home action for importing one.

### Changed

- VM controls are hidden during immersive use and can be revealed on demand.
- Release documentation now describes first-boot Hyprland setup and `.iox`
  compatibility.

### Verification

- XcodeGen project generation completed successfully.
- Swift package fetching completed successfully.
- Full simulator build remains environment-dependent when CoreSimulator or
  SwiftPM diagnostic caches are unavailable.
