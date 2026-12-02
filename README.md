# iOX

iOX is an iOS app for running complete ARM64 Linux virtual machines locally on
iPhone and iPad. It is designed for offline use: the Linux system, files,
networking, graphics, and terminal all run on the device.

## What iOX provides

- Install and manage Ubuntu, Debian, and Arch Linux ARM virtual machines.
- Choose a VM disk size and memory limit during installation.
- Use a graphical Linux desktop or open the serial TTY console.
- Switch iPhone and iPad input between direct touch and trackpad behavior.
- Optionally install Linux `libinput`, `evdev`, and X11 input support for new VMs.
- Boot a VM in TTY-only mode when no graphical desktop session is wanted.
- Use GPU-accelerated Linux graphics through the bundled rendering stack.
- Connect an external display and use the iPhone or iPad as its pointer surface.
- Export and import portable `.iox` virtual-machine archives.
- Save VM screenshots to Photos and export logs for troubleshooting.
- Enable JIT through the bundled helper or an external JIT workflow.

## Touch and TTY settings

Open iOX Settings to choose the default touch behavior:

- **Direct touch** maps taps and drags directly to the Linux display.
- **Trackpad** moves a pointer and uses gestures like a laptop trackpad.
- **Install Linux touch drivers** adds the common `libinput`, `evdev`, and
  `xserver-xorg-input-libinput` packages during first boot of new VMs.

During installation, enable **TTY only** to boot the VM into the text console
and prevent iOX's graphical desktop service from starting. The current image
catalog contains desktop images, so TTY-only mode changes startup behavior; it
does not remove desktop packages already present in a downloaded image.

## Installing iOX

iOS does not allow JIT-enabled virtual-machine apps through the App Store. To
install a development or release IPA:

1. Build or download an unsigned IPA.
2. Sign it with your Apple development account using Sideloadly, AltStore, or
   the included signing script.
3. Launch iOX and complete the JIT setup shown in the app.

The JIT helper must remain embedded inside the app as:

```text
Payload/iOX.app/PlugIns/iOXJITHelper.appex
```

The IPA packaging script removes macOS AppleDouble files so entries such as
`._iOXJITHelper.appex` cannot be mistaken for an additional app extension by
iOS.

## Building from source

Requirements:

- macOS with Xcode and the iOS 18 SDK
- XcodeGen
- Swift Package Manager access to SwiftTerm
- The required rendering and VM frameworks in `Frameworks/`

Generate the Xcode project and build the app:

```sh
xcodegen generate
xcodebuild -project iOX-Linux.xcodeproj \
  -scheme iOX \
  -destination 'generic/platform=iOS' \
  build
```

Build an unsigned IPA:

```sh
Scripts/build-ipa.sh build/iOX-unsigned.ipa
```

Sign and optionally install it on a connected device:

```sh
BUNDLE_ID=com.yourname.iOX \
  Scripts/sign-ipa.sh build/iOX-unsigned.ipa --install DEVICE_UDID
```

The signing script applies the app and helper provisioning profiles, embeds
the profiles, signs nested frameworks in the correct order, and produces a
device-installable signed IPA when valid profiles and certificates are
available.

## Project layout

```text
Sources/Crate/       iOX application UI, VM management, display, input, and JIT
Sources/JITHelper/   embedded iOXJITHelper app extension
Resources/           app metadata, entitlements, and image assets
Frameworks/          VM, graphics, networking, and JIT dependencies
Scripts/             framework fetching, project building, IPA packaging, signing
project.yml          XcodeGen project definition
INSTALL.md           detailed sideloading and signing notes
```

Some internal source and framework names retain their upstream compatibility
names because they are part of the VM engine and public module interfaces. The
application, bundle identifiers, settings, documentation, and user-facing
branding are iOX-specific.

## Current limitations

- A valid Apple signing identity and provisioning profile are required for
  installation on a physical device.
- JIT must be re-enabled according to the selected sideloading workflow after
  the app is reinstalled or the signing period expires.
- Linux touch-driver installation runs for new VMs during first boot; existing
  VMs are not modified automatically.
- TTY-only mode prevents the graphical session from starting but does not
  convert an existing desktop image into a minimal headless distribution.

## License

iOX includes the licenses for the application and bundled third-party
components in `LICENSE` and `THIRD_PARTY_NOTICES.md`.
