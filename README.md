# MiddleTap

**Tap your Mac trackpad with three fingers to middle-click.** MiddleTap is a [Droppy](https://getdroppy.app/) droplet for macOS. It leaves your system gesture settings alone, so you can keep three-finger drag enabled.

Try it on a link to open it in a new tab in browsers that support middle-click.

## Tell your agent

Copy this prompt into a coding agent that can run commands on your Mac.

```text
Build and set up MiddleTap for me on this Mac.

1. Check for Droppy 17+, Apple’s Command Line Tools, Swift 6.2+, Git
   and Python 3. Ask before installing anything missing.
2. Clone https://github.com/shadyar-bk/middle-tap.git or reuse my
   checkout without overwriting local changes. Read AGENTS.md and README.md.
3. Follow the README to get DroppyKit v1.35.0 outside the project.
   Verify its commit against the README, then run bash Tools/build.sh
   from the MiddleTap root. Stop and explain any failed check.
4. Show me the verified .build/MiddleTap.droplet in Finder. Ask before
   adding it to Droppy under Settings → Store → Local droplets.
   If you can’t control the app, walk me through those steps.
5. Let me approve this build, grant Droppy Accessibility access and
   enable Three-finger middle-click. Keep approval prompts enabled.
   Guide me through testing a tap on a link and a three-finger drag.
```

## Set it up yourself

### Build from source

You’ll need **Droppy 17 or later**, Swift 6.2 or later, Git and Python 3. The local build uses Apple’s Command Line Tools and targets your Mac’s architecture. You don’t need an Apple Developer ID certificate for this local build.

Clone the project and the pinned DroppyKit SDK once, keeping the SDK outside the project.

```sh
git clone https://github.com/shadyar-bk/middle-tap.git
cd middle-tap
git clone --depth 1 --branch v1.35.0 https://gitlab.com/droppyformac1/droppykit.git "$HOME/.local/share/droppykit/v1.35.0"
bash Tools/build.sh
```

Already have both checkouts? Run just `bash Tools/build.sh` from the project root. The script looks for Droppy in `/Applications` first, then `~/Applications`.

### Install and use

1. In Droppy, open **Settings → Store → Local droplets**.
2. Select `.build/MiddleTap.droplet` and approve this build only. Press **⌘⇧G** in the file picker to enter the hidden folder’s path.
3. Allow **Accessibility** for Droppy and turn on **Three-finger middle-click** in MiddleTap’s settings. It starts off.
4. Point at a link, tap lightly with three fingers and lift without sliding. Dragging cancels the tap.

To stop, turn off the switch or remove the droplet.

## Privacy and compatibility

MiddleTap processes finger positions locally and discards them. It sends a middle-click to the app under the pointer when you lift your fingers. It does not intercept macOS events.

MiddleTap uses a private trackpad API. A macOS update could break the gesture or crash Droppy. Store review is still required for the private API and synthetic mouse input.

<details>
<summary>Build details and tests</summary>

DroppyKit v1.35.0 is pinned to commit `9627ba67293990625e1d3d425cdf11da081d0d67`. Set `DROPPYKIT_ROOT` if your SDK checkout is elsewhere.

The local build substitutes Xcode-only macros in temporary SDK sources and links against Droppy’s framework. It checks gestures, signing, linkage, API compatibility and bundle loading before replacing the previous build. Tests never activate the droplet or send real clicks.

For a universal build with Xcode 26 or later, use the [official DroppyKit tool](https://getdroppy.app/docs/droppykit/add-spm). Bare SwiftPM output can embed a second copy of DroppyKit.

```sh
"${DROPPYKIT_ROOT:-$HOME/.local/share/droppykit/v1.35.0}/Scripts/droppykit" build
```

Run just the gesture tests without Droppy or the SDK:

```sh
mkdir -p .build
swiftc -swift-version 6 Sources/MiddleTap/Tap.swift Tests/main.swift -o .build/test
.build/test
```

All three fingers must land within 100 ms. The tap must last 30–220 ms. Extra fingers, a mouse button press or movement beyond the tolerance cancel it.

</details>

[MIT license](LICENSE) · [Changelog](CHANGELOG.md)
