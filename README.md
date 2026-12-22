# Coffee Cup

A tiny macOS menu bar app. Click the coffee cup and your Mac stays awake: no idle sleep, no display sleep, no screen saver, no automatic lock. Click again and it goes back to normal.

- **Left-click** the cup to toggle (filled cup = awake).
- **Right-click** for a menu with Open at Login and Quit.

It only blocks *automatic* sleep and lock. Closing the lid or choosing Sleep / Lock Screen yourself still works as usual.

## Build

Requires macOS 13+ and the Xcode Command Line Tools (`xcode-select --install`).

```sh
sh build.sh
open ~/Applications/Coffee\ Cup.app
```

If the compiler complains that the SDK is not supported, point it at a matching one:

```sh
COFFEECUP_SDK=/Library/Developer/CommandLineTools/SDKs/MacOSX15.5.sdk sh build.sh
```

## How it works

`main.swift` holds two IOKit power assertions (`PreventUserIdleDisplaySleep` and `PreventUserIdleSystemSleep`) while the cup is on, and releases them when it is off or the app quits. `icon.swift` draws the app icon.
