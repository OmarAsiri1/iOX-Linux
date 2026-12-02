# Changelog

All notable changes to iOX are documented here.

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
