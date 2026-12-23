# The animated iOS clock

The Clock icon on iPhone shows the exact time, with a smooth second hand. In Low Power Mode, the hand ticks once per second instead. This repository explains how it works and recreates it.

- `web/index.html`: the live demo. Open it in a browser, nothing to install.
- `ClockIOS.xcodeproj`: the iPhone and iPad app, in SwiftUI (iOS 17 or later).
- `ClockIOS/`: the app's source code.

## Run the app

Open `ClockIOS.xcodeproj` in Xcode 16 or later, pick a simulator, then Run (⌘R).

On a real iPhone: in Signing & Capabilities, choose your team and replace the `com.example.ClockIOS` identifier. To see the second hand tick, turn on Low Power Mode in Settings → Battery.

## How iOS does it

Observed in the `SpringBoardHome` framework of iOS 27.2.1 (iPhone 15 Pro).

The icon is not an animated image. It is a view, `SBHClockApplicationIconImageView`, drawn by the Home Screen even when the Clock app is closed. It stacks a background and one layer per hand, then rotates the layers to match the system time.

| | Normal | Low Power Mode |
|---|---|---|
| Driver | `CADisplayLink` | timer rescheduled every second |
| Requested rate | 8 or 10 fps (maximum allowed: 120) | 1 update per second |
| Second hand | second + fraction | whole second |

The second hand moves 6° per second. At 10 fps, each step is 0.6°, which looks smooth on a small icon.

### What is inferred

Some system calls have no readable name in the binaries studied. The link to Low Power Mode and the names of the drivers are inferred from method names (`sweepsSecondHand`, `lowPowerModeDidChange:`, `_resetDisplayLink`, `_resetTickTimer`) and from their logic. What decides between 8 and 10 fps is still unknown.

## Differences from Apple's icon

- The 60 fps mode is an addition.
- The drawing is an imitation and does not use the exact dimensions.
- A third-party app cannot animate its own Home Screen icon this way.

Independent project, not affiliated with Apple. No Apple code or artwork is included.
