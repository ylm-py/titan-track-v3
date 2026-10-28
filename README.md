# TitanTrack

TitanTrack is a mobile-friendly React app. The frontend connects directly to Firebase Authentication and Cloud Firestore; no local backend server is required.

## Run locally

1. Install Node.js and npm.
2. From the repository root, install dependencies and start Vite:

   ```bash
   npm install
   npm run dev
   ```

Vite prints a local URL and a network URL. Open the network URL on a phone connected to the same Wi-Fi to use the app on that device.

## Connect Firebase

1. In the Firebase Console, create or select a project, add a Web app, and create a Cloud Firestore database.
2. In **Authentication > Sign-in method**, enable **Email/Password** and **Google** sign-in.
3. Copy `frontend/.env.example` to `frontend/.env.local` and fill in the values from the Firebase Web app configuration.
4. For App Check, register the web app with reCAPTCHA Enterprise in **App Check**, then set its site key as `VITE_RECAPTCHA_ENTERPRISE_SITE_KEY` in `.env.local`. Start in monitoring mode; enforce App Check for Authentication (Preview) and Cloud Firestore after valid requests appear in the metrics.
5. Apply the rules in `firestore.rules` in **Firestore Database > Rules**. They require verified email, allow read-only access to the exercise catalog, and restrict workout/profile writes to each user's `users/{uid}` document.
6. Restart the Vite server after editing `.env.local`.

The app keeps unverified users on the verification screen, and Firestore rules independently deny their data access. Firebase web configuration and the App Check site key are public client values. Resending is throttled in the UI for 60 seconds; Firebase also applies account and email quotas and abuse protections. Client throttling is bypassable and App Check is defense-in-depth, not a guarantee against a distributed attack. Without Firebase settings, the app remains usable with browser-local storage.

## Build

```bash
npm run build
```

## Import exercise dataset

From the repository root, preview the bundled dataset without connecting to Firebase:

```bash
npm run import:exercises -- --project YOUR_FIREBASE_PROJECT_ID --dry-run
```

Authenticate once using Google Cloud Application Default Credentials (requires Google Cloud CLI):

```bash
gcloud auth application-default login
```

Your account needs Firestore write permissions on the target project (for example, the Cloud Datastore User IAM role). Then run:

```bash
npm run import:exercises -- --project YOUR_FIREBASE_PROJECT_ID
```

The Admin SDK bypasses Firestore client rules; this is a local maintenance command, not a frontend endpoint. No admin secrets belong in the frontend or in git. The command targets the project's default database and writes dataset records to `exercises/{id}` using merge upserts: matching fields update, missing documents are inserted, and extra fields and unrelated documents are preserved. Each batch is atomic, not the entire import; rerun after a failure to finish safely. Every run incurs Firestore writes, even for unchanged records.

Media attribution and local image/GIF paths are preserved, but media files are not uploaded. This imports individual exercises, not prebuilt programs or user workout sessions.

Run `npm run test:import` to validate the dataset and import behavior without a live database.

## Exercise catalog

After publishing the updated Firestore rules, verified users can browse `exercises` directly from Firebase. The library and workout picker share search by exercise name, equipment, body part, and target muscle, with body-part/equipment filters and paged results. Adding an exercise starts a workout if needed, or adds it to the current workout; duplicates are disabled. Profile, active workout, and history continue to save under `users/{uid}`.

The catalog is fetched once per signed-in session and refreshed with the refresh button. Searches and result pages are local, not new database queries. Each full fetch reads the catalog documents, so refreshes incur Firestore reads. New workout entries retain exercise names and muscle groups, and old `ex_*` entries remain readable via a compatibility lookup.

Local dataset image/GIF paths are not hosted assets. The app only displays HTTPS image URLs stored in `image`, with the record's attribution. Host media only with the required Gym visual rights; see `exercises-dataset-main/NOTICE.md`. No random placeholder photos or prebuilt workout templates remain.

Run `npm run test:catalog` (Node.js 22.18+ or 24) to test dataset mapping, searching, selection, and history compatibility without a database.
