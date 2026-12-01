# TitanTrack

Workout tracker I built for my own training. Log sets and reps, follow a weekly plan, track PRs and bodyweight. Works on the phone as an installable PWA, offline included.

Live: https://ylm-py.github.io/titan-track-v3/

## Features

- Library of 5,600+ exercises, searchable by name, equipment, body part and target muscle
- Routines and a workout logger with rest timer, PR detection and estimated 1RM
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

To use your own Firebase project: create a web app, enable Email/Password, Google (and Apple if needed) in Authentication, create a Firestore database and publish `firestore.rules`.

Load the exercise catalog:

```bash
gcloud auth application-default login
npm run import:exercises -- --project YOUR_PROJECT_ID --dry-run   # check first
npm run import:exercises -- --project YOUR_PROJECT_ID
```

Tests:

```bash
npm run test:import
npm run test:catalog
```

## Roadmap

See [ROADMAP.md](ROADMAP.md).
