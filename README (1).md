# Press Macro (UNTESTED source)

Plays your Press Planner plan by injecting touches into whatever app is in front.
Needs a device that can install apps with private entitlements (TrollStore or jailbreak).

## Build (Mac)
1. Xcode > New Project > iOS App, name `PressMacro`, SwiftUI, Swift, iOS 15+.
2. Delete the default ContentView/App files. Drag in: Macro.swift, Engine.swift, PressMacroApp.swift, Injector.h, Injector.m, PressMacro-Bridging-Header.h.
3. Build Settings > "Objective-C Bridging Header" = PressMacro/PressMacro-Bridging-Header.h
4. Signing & Capabilities > Background Modes > tick "Audio, AirPlay and Picture in Picture".
5. `brew install ldid`, then run ./build.sh in the project folder (put entitlements.plist beside the .xcodeproj).
6. Install PressMacro.tipa with TrollStore.

## Use
Export JSON in Press Planner, paste it into the app, Load. Set orientation, test-tap each spot in the game, then Start.

## If it does nothing
- Status says "Injector failed": entitlements not applied, or this iPadOS changed the private API.
- Taps land in the wrong place: toggle Landscape A/B, then nudge the sliders.
- Taps ignored by the game: try the 'Test tap' on the Home Screen first to confirm injection works at all.
