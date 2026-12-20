# MiddleTap

A local droplet for Droppy 17 or later for middle-clicking with a light three-finger tap on the default Mac trackpad. It does not change macOS gesture settings.

## Install

In Droppy → Settings → Store → Local droplets, choose MiddleTap.droplet. Approve this build only. In its settings, allow Accessibility for Droppy and enable Three-finger middle-click. Tap a link to test, then slide three fingers on a title bar to verify native dragging. The switch starts off. Turn it off or remove the droplet to stop.

All three fingers must land within 100 ms. Lift by 220 ms. Extra fingers, a detected mouse button press, or movement outside a small tolerance cancel the tap. This does not intercept macOS events. It relies on a private, undocumented trackpad interface that may change or crash Droppy after a system update. It processes positions locally and neither saves nor transmits them. On release, the droplet posts a middle-button down and up at the current pointer location. This can affect any app under the pointer.

## Build from source

Use macOS with Swift 6.2 or later, Git, Python 3 and an installed copy of Droppy. Tested on Apple Silicon with macOS 27.3, Swift 6.4.4 and DroppyKit 1.35.0. The local build targets the current Mac architecture.

From the project root, fetch the official SDK once into a separate directory. Skip the clone if you already have that tag checked out.

```sh
export DROPPYKIT_ROOT="$HOME/.local/share/droppykit/v1.35.0"
git clone --depth 1 --branch v1.35.0 https://gitlab.com/droppyformac1/droppykit.git "$DROPPYKIT_ROOT"
git -C "$DROPPYKIT_ROOT" rev-parse HEAD
```

The expected commit is `9627ba67293990625e1d3d425cdf11da081d0d67`. The path above is the default. To use another checkout, set `DROPPYKIT_ROOT` to its absolute path.

### Official SDK build

With Xcode 26 or later selected, run the [DroppyKit build tool](https://getdroppy.app/docs/droppykit/add-spm) from the project root. It builds a universal bundle and validates dynamic linkage. Never distribute bare SwiftPM output because it can embed a second copy of DroppyKit.

```sh
"$DROPPYKIT_ROOT/Scripts/droppykit" build
```

### Local build with Command Line Tools

Install Droppy 17 or later. The script checks `/Applications/Droppy.app` first, then `~/Applications/Droppy.app`. It uses the first copy containing the DroppyKit framework binary and prints the selected path.

```sh
bash Tools/build.sh
```

Every run builds in a fresh temporary directory and replaces `.build/MiddleTap.droplet` after verification. No manual cache cleanup is needed. The script generates a compile-time module from temporary SDK sources with substitutes for Xcode-only macros. The bundle links dynamically to Droppy's installed framework. Use the script for the local bundle. The Swift package also defines a development harness.

The script runs synthetic gesture tests, verifies the ad hoc signature, checks framework linkage and API compatibility, then loads the bundle and checks the principal, identity and settings interface in a separate process. It never activates the droplet or sends clicks. To run only the gesture tests without Droppy or the SDK, use

```sh
mkdir -p .build
swiftc -swift-version 6 Sources/MiddleTap/Tap.swift Tests/main.swift -o .build/test
.build/test
```

## Distribution

This is a local build. Store lint flags private API use and synthetic input. Both need maintainer review and no exceptions have been granted. The creator image is a scaffold placeholder. The MIT license covers the project code. Obtain Droppy and DroppyKit separately.
