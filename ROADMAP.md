# Roadmap

What's done and what I want to build next. "Next" is in order, "Later" is not. Neither is a promise.

## Done

### Website and iPhone

- Exercise library (1,300+ exercises) with search
- Routines with target reps, rest and a note per exercise
- Workout logger with rest timer, last time's numbers, missed sets, reordering and swapping exercises
- Warm-up sets, left out of volume, records, sets per muscle and last time's numbers
- Next weight suggestion: more after every set reached the target, less after three workouts without progress
- Bar weight included in every barbell log, with the bar and the plates per side shown
- Exercise page: records, estimated 1RM over time and every past workout
- New records marked while logging
- Swaps for the same muscle first, and only for the equipment my gym has
- "How to do it": start and end position, steps and a form video link
- Weekly plan with today's routine on the home screen
- Editing past workouts, bodyweight log with two decimals and chart
- Analytics: total volume, volume per workout, sets per muscle group
- Email and Google sign-in, Firestore sync, offline use, reminders

### Website only

- Starter programs (PPL, Upper/Lower, Full Body, 5x5)
- Month calendar with logged days and streak
- Apple sign-in, guest mode, installable PWA

### iPhone only

- Sets start with last time's weight and reps
- Weigh-ins for any past day, with editing and the change since the last one
- Muscle map on exercises, routines and plan, and a weekly map of sets per muscle
- Drawings of the start and end position for 27 exercises
- Live Activity with rest controls, Home Screen and Lock Screen widget, rest timer notifications

## Next

1. **Tests on every pull request.** Type check, all tests and an iOS build. Replace the full dataset in the catalog test with a small sample so it runs anywhere.

### Small ones

- Website: start sets from last time, like the iPhone
- Website: weigh-ins for a past day, like the iPhone
- Website: keep the exercise list in the browser instead of downloading it on every visit
- iPhone: starter programs, month calendar and streak
- Goal line on the bodyweight chart
- Add a past workout
- Choose Sunday or Monday as the first day of the week

## Later

- **One document per workout.** Everything is in one Firestore document, which is limited to 1 MB (roughly 500 workouts), and the last device to save wins. Splitting it removes both problems. Not urgent until the history gets close to that.
- **Safe sync.** The website loads the data once and then saves the whole document, so an old tab can overwrite a workout logged on the phone. An edge case with one user.
- **Backup.** Export and import everything as JSON. Do it before splitting the document.
- Muscle map and drawings on the website
- Drawings for more exercises, browsing the library by muscle
- Weekly sets target per muscle, with a hint when one is behind
- Supersets, drop sets, timed sets and cardio
- RPE / RIR column
- Plate calculator: which plates to put on each side
- Move a session to another day, A/B/C rotation
- Yearly heatmap, progress photos
- Apple Health: save workouts and bodyweight
- Apple Watch app: tick sets and see the rest timer
- TestFlight, so the iPhone app doesn't expire every 7 days (needs a paid Apple account)
- Import from Strong / Hevy / FitNotes
- Delete account and data from the app

## Dropped

- Native app with Capacitor: replaced by the SwiftUI app in `ios/`
