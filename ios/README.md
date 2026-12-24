# TitanTrack for iOS

A native SwiftUI version of TitanTrack. It signs in to the same Firebase project and
reads and writes the same `users/{uid}` document as the website, so routines, plan and
history stay in sync between the two.

## What it adds over the web app

- Rest timer notifications that fire on time, even with the app closed.
- A Live Activity on the Lock Screen and in the Dynamic Island during a workout, with
  Skip rest, +15 s and Pause buttons that work without opening the app.
- A home screen and Lock Screen widget: today's routine, "Workout done", or rest day.
- Workout reminders on the training days of the plan.

## Requirements

- Xcode 26.1 or later. The deployment target is iOS 26.1.
- An iPhone on iOS 27 needs Xcode 27 to install the app.
- A free Apple account works. Apps installed this way expire after 7 days; build
  again from Xcode to renew.

## Setup

1. Download the Firebase config (it is not in git):

   ```bash
   firebase apps:sdkconfig IOS 1:132714350165:ios:e9c57d4b54084fa1a436dc --project titan-track-87f3b -o ios/TitanTrack/GoogleService-Info.plist
   ```

2. Open `ios/TitanTrack.xcodeproj`. Xcode downloads Firebase and Google Sign-In
   through Swift Package Manager.
3. In Signing & Capabilities, pick your team for both the TitanTrack and
   TitanTrackWidgetsExtension targets.
4. Run on a simulator or your iPhone.

In the simulator, "Use demo account" on the sign-in screen opens a made-up lifter with
15 workouts, 3 routines, a plan and 6 weigh-ins. It never talks to Firestore, resets on
each launch, and is compiled only into debug builds for the simulator. Relaunch the app
before signing in with a real account.

## Layout

```
ios/
  TitanTrack/            the app
    App/                 entry point, navigation, service wiring
    Core/Models/         Codable types matching frontend/types.ts
    Core/Logic/          workout rules ported from frontend/utils/exercises.ts
    Core/Sync/           Firestore sync and widget data
    Core/Auth/           Google and email sign-in
    Core/Workout/        rest timer, pause, Live Activity
    Core/Catalog/        exercise list and photos
    Core/Muscles/        muscle names, body artwork, sets per muscle
    Core/Demo/           demo account, debug simulator builds only
    Features/            one folder per screen
    Resources/           exercise-photos.json (copy of frontend/public/), body-map.json
    Assets.xcassets/     colors, icon, Drawings/ (exercise drawings, named by catalog ID)
  Shared/                Live Activity data and button intents, used by both targets
  TitanTrackWidgets/     the widget and Live Activity UI
  TitanTrackTests/       Swift Testing unit tests
```

## Data rules shared with the web app

- `profile`, `activeWorkout`, `program` and each plan day's `templateId` are written
  as null when empty, because the web validator expects those keys.
- Other empty optional fields are left out, never written as empty values.
- A set ticked at 0 reps is marked `missed` and never counts as a working set.
- Each save writes the whole document, like the web app, so the last device to save
  wins.
- If the iOS app cannot read the document, it turns saving off so it never
  overwrites data it did not understand.

## Tests

```bash
cd ios
xcodebuild test -project TitanTrack.xcodeproj -scheme TitanTrack -destination 'platform=iOS Simulator,name=iPhone 17 Pro'
```

If `frontend/public/exercise-photos.json` changes, copy it to `ios/TitanTrack/Resources/`.
