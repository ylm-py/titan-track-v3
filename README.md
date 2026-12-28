# TitanTrack

Workout tracker I built for my own training. Log sets and reps, follow a weekly plan, track PRs and bodyweight. Works on the phone as an installable PWA, offline included.

Live: https://ylm-py.github.io/titan-track-v3/

## iPhone app

<p align="center">
  <a href="docs/ios-demo.mp4"><img src="docs/ios-demo.webp" width="300" alt="The iPhone app: starting a workout, the exercise drawings, ticking a set, the rest timer, the volume chart and the muscle map in light and dark mode"></a>
</p>

A native SwiftUI version in [`ios/`](ios/README.md), synced with the same account as the website. It adds rest timer notifications, a Live Activity, a widget, exercise drawings and a weekly muscle map. The numbers in the video are sample data.

## Features

- Library of 5,600+ exercises, searchable by name, equipment, body part and target muscle
- Routines and a workout logger with rest timer, PR detection and estimated 1RM
- Per-exercise targets in routines (reps, rest, a note such as a starting weight), shown in the logger; the rest timer uses the exercise's rest
- "How to do it" panel in the logger: start/end photos for about 300 common exercises, the steps, and a YouTube search link for every exercise
- Plan page: install a starter program (PPL, Upper/Lower, Full Body, 5x5) and get a weekly schedule
- Month calendar with logged days and streak
- History you can edit, bodyweight chart, analytics
- Email, Google and Apple sign-in, or guest mode
- Data synced with Firestore, cached locally so the app stays usable without a connection

## Stack

React, TypeScript, Vite, Recharts, Firebase (Auth, Firestore, App Check), GitHub Actions for deployment to GitHub Pages.

There is no backend server. The app talks to Firebase directly and access control is done in `firestore.rules`: a user must have a verified email and can only read and write their own `users/{uid}` document. The exercise catalog is read-only.

## Some choices

- **Local first, then sync.** Every change is saved to localStorage right away and pushed to Firestore with a 1.5 s debounce. Logging a set doesn't wait for the network and it keeps Firestore writes low.
- **Catalog loaded once per session.** Search and pagination run on the client, so typing in the search bar doesn't cost a read every time.
- **Import script outside the app.** The exercise dataset is loaded with a Node script using the Admin SDK (`scripts/importExercises.mjs`), so no admin credentials end up in the frontend.

## Run locally

```bash
npm install
cp frontend/.env.example frontend/.env.local   # fill with your Firebase web config
npm run dev
```

Without Firebase config the app still runs and keeps data in the browser.

`npm run dev` adds a "Demo account (dev)" button to the welcome page: a made-up lifter with 15 workouts, 3 routines, a plan and 6 weigh-ins. It stays in the browser, never reaches Firestore, and is left out of production builds.

To use your own Firebase project: create a web app, enable Email/Password, Google (and Apple if needed) in Authentication, create a Firestore database and publish `firestore.rules`.

Load the exercise catalog:

```bash
gcloud auth application-default login
npm run import:exercises -- --project YOUR_PROJECT_ID --dry-run   # check first
npm run import:exercises -- --project YOUR_PROJECT_ID
```

The website's exercise photos come from [free-exercise-db](https://github.com/yuhonas/free-exercise-db). Its data is public domain, but its author says the rights of the photos are unclear, so the iPhone app does not use them and the website will replace them. The catalog's own media can't be reused without a license from its owner, so it isn't shown. The two datasets name exercises differently, so `frontend/public/exercise-photos.json` maps catalog IDs to photo folders. To rebuild it:

```bash
curl -L -o /tmp/free-exercises.json https://raw.githubusercontent.com/yuhonas/free-exercise-db/main/dist/exercises.json
npm run build:photos -- --photos /tmp/free-exercises.json
```

Only exact name matches and a short hand-checked alias list are kept. Exercises without a match show the steps and a YouTube link instead.

The muscle map in the iOS app uses the body artwork from [react-native-body-highlighter](https://github.com/HichamELBSI/react-native-body-highlighter) (MIT, notice in `ios/TitanTrack/Resources/body-map-license.txt`). To rebuild it:

```bash
npm pack react-native-body-highlighter && tar xzf react-native-body-highlighter-*.tgz
npm run build:body -- --package package
```

The iPhone app lists the licences of everything it includes. After adding or updating a Swift package, build the app once and run `npm run build:licenses`.

Tests:

```bash
npm run test:import
npm run test:catalog
npm run test:photos
npm run test:body
npm run test:targets
npm run test:session
npm run test:format
npm run test:demo
```

## Roadmap

See [ROADMAP.md](ROADMAP.md).
