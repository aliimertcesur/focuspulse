# FocusPulse

<p>
  <a href="https://github.com/aliimertcesur/focuspulse/actions/workflows/ci.yml"><img src="https://github.com/aliimertcesur/focuspulse/actions/workflows/ci.yml/badge.svg?branch=main" alt="Swift CI" /></a>
  <img src="https://img.shields.io/badge/Swift-6.0-F05138.svg?logo=swift&logoColor=white" alt="Swift 6" />
  <img src="https://img.shields.io/badge/Platform-iOS_17%2B-000000.svg?logo=apple&logoColor=white" alt="iOS 17+" />
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-10B981.svg" alt="License: MIT" /></a>
</p>

**FocusPulse** is a native iOS focus timer, habit streak, and productivity analytics application built with **Swift 6**, **SwiftUI**, **`@Observable`**, and **Apple `Swift Charts`** on a modular **Swift Package Manager** architecture.

## App Preview (iPhone 18 Pro)

| Pomodoro Focus Ring | Weekly `Swift Charts` | Session History |
| :---: | :---: | :---: |
| <img src="docs/screenshots/timer.png" width="260" alt="Pomodoro Focus Ring" /> | <img src="docs/screenshots/analytics.png" width="260" alt="Weekly Swift Charts" /> | <img src="docs/screenshots/sessions.png" width="260" alt="Session History" /> |

## Key Engineering Highlights

- **Modular Swift Package Architecture (`FocusPulseCore`):** Isolates domain models, the Pomodoro state machine, streak analytics, and persistence into a standalone Swift 6 package verified independently by fast `XCTest` suites.
- **Swift 6 Strict Concurrency (`Sendable` & `@MainActor`):** Value-type domain models and repository contracts conform to `Sendable`, paired with structured async `Task` timers inside an `@MainActor @Observable` view model.
- **Native Apple Frameworks:** Built entirely with first-party Apple frameworks (`SwiftUI`, `Observation`, `Charts`, `Foundation`) with zero external third-party runtime dependencies.
- **Reproducible Xcode Project (`XcodeGen`):** Uses `project.yml` to generate clean Xcode project files on demand without merge-prone `.pbxproj` diffs.

## Project Structure

```text
FocusPulse/
├── Package.swift                  # Swift 6 modular package manifest
├── project.yml                    # XcodeGen iOS app specification
├── Sources/FocusPulseCore/
│   ├── Models/                    # Sendable FocusSession & FocusCategory
│   ├── Engine/                    # Value-type PomodoroTimerState machine
│   ├── Analytics/                 # Consecutive day streak & 7-day aggregator
│   └── Persistence/               # Atomic ISO-8601 JSONFocusRepository
├── Tests/FocusPulseCoreTests/     # Deterministic UTC unit test suite (8 tests)
└── App/                           # Native SwiftUI, @Observable & Swift Charts UI
```

## Getting Started

```bash
# Run modular Swift 6 unit test suite
swift test

# Generate Xcode project & open in Xcode (requires XcodeGen)
xcodegen generate
open FocusPulse.xcodeproj
```

## License

Released under the [MIT License](LICENSE).
