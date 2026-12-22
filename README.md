# IronLog

A clean, native **iOS-only** workout tracker built with **SwiftUI** and **SwiftData** (iOS 17+), plus a zero-dependency installable **PWA** you can use right now on your iPhone.

## Use on iPhone Right Now (Free, Saves Locally)
Open **[https://mgiorgio23.github.io/ironlog/](https://mgiorgio23.github.io/ironlog/)** in Safari, then tap **Share → Add to Home Screen**. All workouts save persistently on your device via `localStorage` and work offline via the service worker in `web/`.

## Features (v1)
- **Live Workout Logger:** Start an empty workout or repeat a previous session in one tap. Log sets, reps, weight, set types (Warm-up, Working, Drop, Failure), and notes with a live elapsed timer, volume counter, haptic checkmarks, and a floating resume mini-bar.
- **Previous Session Hints:** Inline `PREV` column shows your last logged weight and reps for each exercise—tap it to autofill.
- **Workout History:** Completed sessions grouped by month, searchable by title or exercise, with estimated 1RM (Epley formula), editable notes, repeat workout, and delete.
- **Exercise Library:** 40+ pre-seeded exercises across all major muscle groups with search, muscle-group filter chips, favorites, custom exercise creation, and per-exercise session history.
- **Units & Privacy:** Switch between `lb` and `kg` in Settings without rounding drift. All data stays on-device via SwiftData.
- **HealthKit Ready:** Includes a `WorkoutHealthExporting` protocol hook so Apple Health export can be wired up once the HealthKit capability is enabled.

## Project Structure
```text
IronLog/
├── IronLog/
│   ├── App/           # IronLogApp, RootTabView
│   ├── Models/        # SwiftData models (Exercise, Workout, WorkoutExercise, WorkoutSet)
│   ├── Data/          # SeedData + in-memory preview container
│   ├── Services/      # WorkoutService (repeat, previous sets, finish, HealthKit hook)
│   ├── Utilities/     # Formatters, IronTheme
│   ├── Views/
│   │   ├── Components/
│   │   ├── Workout/
│   │   ├── History/
│   │   ├── Exercises/
│   │   └── Settings/
│   └── Assets.xcassets/
├── IronLogTests/      # XCTest unit tests
├── project.yml        # XcodeGen configuration
└── .github/workflows/ios-build.yml
```

## How to Run in Xcode (Mac)
1. Install [XcodeGen](https://github.com/yonaskolb/XcodeGen) if you want to regenerate the project:
   ```bash
   brew install xcodegen
   cd IronLog
   xcodegen generate
   ```
2. Open `IronLog.xcodeproj` in Xcode 15+.
3. Select your **Team** under **Signing & Capabilities** and change `com.example.ironlog` to your own unique bundle identifier.
4. Pick an iPhone simulator or plug in your iPhone and press **Run (`⌘R`)**.

## Cloud Builds (No Mac Required)
Push this repository to GitHub to run `.github/workflows/ios-build.yml`, which generates the Xcode project, builds for iOS Simulator, and executes `IronLogTests` on `macos-15`.

## Suggested v2 Roadmap
- Built-in rest timer with Live Activities / Dynamic Island
- Saved workout templates & routines
- Progress charts (volume & estimated 1RM over time with Swift Charts)
- Personal Record (PR) detection & badges
- Apple HealthKit workout export
