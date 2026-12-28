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
- Backup exercise per routine exercise: one tap swaps it in when the machine is taken, one tap swaps back
- Editing past workouts, bodyweight log with two decimals and chart
- Weight goal: goal line and weekly rate, with "on track", "too slow" or "too fast" against a target range
- Analytics: total volume, volume per workout, sets per muscle group
- Email and Google sign-in, Firestore sync, offline use, reminders

### Website only

- Starter programs (PPL, Upper/Lower, Full Body, 5x5)
- Month calendar with logged days and streak
- Apple sign-in, guest mode, installable PWA

### iPhone only

- Sets start with last time's weight and reps
- Weigh-ins for any past day, with editing and the change since the last one
- Setting the weight goal and the target range, and the date the goal is reached at the current rate
- Move, change or skip a session on one date. The weekly plan stays as it is, and the website, the widget and the reminders follow
- Deload week: same weights, half the sets, no weight suggestions, and a hint when one is due
- Add a past workout, change the date and duration of any workout
- Undo after deleting a set or an exercise, swipe a set to copy or delete it
- Screen stays on during a workout
- Muscle map on exercises, routines and plan, and a weekly map of sets per muscle
- Drawings of the start and end position for 27 exercises
- Routine page with a drawing, sets, reps, rest and note for each exercise. A tap opens how to do it
- Plain exercise names: "Seated Leg Curl" instead of "lever seated leg curl"
- Live Activity with rest controls, Home Screen and Lock Screen widget, rest timer notifications
- Safe sync: a save joins its changes with the newest cloud copy, so two devices keep each other's edits. Without signal, changes wait on the phone
- Sign in with Apple
- Delete the account and all its data
- Privacy policy, help page and licences in the app, and a note on what BMI means

## Next

**App Store release.** The code is ready for a first review. Left: paid team in Xcode, screenshots, store page, a test account for the reviewer, a test on iPad and with a new account.

1. **Log a set from the Lock Screen.** A button on the Live Activity that ticks the next set and starts the rest.
2. **More muscle map views.** Which muscles are still recovering and which have not been trained lately, with a weekly sets target per muscle.
3. **Plate calculator.** Which plates to put on each side, from the plates my gym has.
4. **Reps in reserve (RIR)** per set, to make the weight suggestions smarter.
5. **Supersets and timed sets.**
6. **Tests on every pull request.** Type check, all tests and an iOS build. Replace the full dataset in the catalog test with a small sample so it runs anywhere.

### Small ones

- Website: start sets from last time, like the iPhone
- Website: weigh-ins for a past day, like the iPhone
- Website: move or skip a session, plan a deload, set the weight goal and choose backups, like the iPhone
- Website: readable routine cards and plain exercise names, like the iPhone
- Website: keep the exercise list in the browser instead of downloading it on every visit
- iPhone: starter programs, month calendar and streak
- Choose Sunday or Monday as the first day of the week

## Later

- **Apple Health.** Save workouts and bodyweight. First check that it works with a free Apple account.
- **Claude connection.** A small private tool that lets Claude read the history and fix logs.
- **One document per workout.** Everything is in one Firestore document, which is limited to 1 MB (roughly 500 workouts), and the last device to save wins. Splitting it removes both problems. Not urgent until the history gets close to that.
- **Safe sync on the website.** The iPhone does this already. The website still loads the data once and then saves the whole document, so an old tab can overwrite a workout logged on the phone.
- **Backup.** Export and import everything as JSON. Do it before splitting the document.
- Muscle map and drawings on the website
- Drawings for more exercises, browsing the library by muscle
- Drop sets and cardio
- A/B/C rotation
- Yearly heatmap, progress photos
- Apple Watch app: tick sets and see the rest timer
- Import from Strong / Hevy / FitNotes
- Website: delete the account, and replace the exercise photos, whose rights are unclear

## Dropped

- Native app with Capacitor: replaced by the SwiftUI app in `ios/`

## Not planned

Accounts and extras for other people: 27 languages, passkeys, admin dashboard, webhooks, modules to switch on and off, strength ratios, a built-in AI coach. This is a personal app.
