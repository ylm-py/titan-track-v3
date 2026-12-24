# Roadmap

What's done and what I want to build next. "Next" is in order, "Later" is not. Neither is a promise.

## Done

### Website and iPhone

- Exercise library (1,300+ exercises) with search
- Routines with target reps, rest and a note per exercise
- Workout logger with rest timer, last time's numbers, missed sets, reordering and swapping exercises
- "How to do it": start and end position, steps and a form video link
- Weekly plan with today's routine on the home screen
- Editing past workouts, bodyweight log and chart
- Analytics: total volume, volume per workout, sets per muscle group
- Email and Google sign-in, Firestore sync, offline use, reminders

### Website only

- Starter programs (PPL, Upper/Lower, Full Body, 5x5)
- Month calendar with logged days and streak
- PR detection and estimated 1RM
- Apple sign-in, guest mode, installable PWA

### iPhone only

- Sets start with last time's weight and reps
- Muscle map on exercises, routines and plan, and a weekly map of sets per muscle
- Drawings of the start and end position for 27 exercises
- Live Activity with rest controls, Home Screen and Lock Screen widget, rest timer notifications

## Next

1. **Safe sync.** The website loads the data once and then saves the whole document, so an old tab can overwrite a workout logged on the phone. Listen for changes there, like the iPhone app does. In both apps, never save until the account's data has really loaded.
2. **Backup.** Export and import everything as JSON. Needed before the next step.
3. **One document per workout.** Everything is in one Firestore document, which is limited to 1 MB (roughly 500 workouts), and the last device to save wins. Splitting it removes both problems.
4. **Warm-up sets.** Mark a set as warm-up so it doesn't count in volume, records, sets per muscle or last time's numbers.
5. **Next weight suggestion.** When every set reaches the top of the target reps, suggest more weight next time. After two stalls, suggest a lighter week.
6. **Exercise page.** Best sets, estimated 1RM over time and past sessions for one exercise, on both apps. Brings PRs to the iPhone.
7. **Better swaps.** When swapping, list exercises for the same muscle first, and filter by the equipment my gym has.
8. **Tests on every pull request.** Type check, all tests and an iOS build. Replace the full dataset in the catalog test with a small sample so it runs anywhere.

### Small ones

- Website: start sets from last time, like the iPhone
- Website: keep the exercise list in the browser instead of downloading it on every visit
- iPhone: starter programs, month calendar and streak
- Goal line on the bodyweight chart
- Add a past workout
- Choose Sunday or Monday as the first day of the week

## Later

- Muscle map and drawings on the website
- Drawings for more exercises, browsing the library by muscle
- Weekly sets target per muscle, with a hint when one is behind
- Supersets, drop sets, timed sets and cardio
- RPE / RIR column, plate calculator
- Move a session to another day, A/B/C rotation
- Yearly heatmap, progress photos
- Apple Health: save workouts and bodyweight
- Apple Watch app: tick sets and see the rest timer
- TestFlight, so the iPhone app doesn't expire every 7 days (needs a paid Apple account)
- Import from Strong / Hevy / FitNotes
- Delete account and data from the app

## Dropped

- Native app with Capacitor: replaced by the SwiftUI app in `ios/`
