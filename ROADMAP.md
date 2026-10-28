# Roadmap

What's done and what I want to build next. Rough order, not a promise.

## Done

- Exercise library (5,600+ exercises) with search and filters
- Routines, workout logger with rest timer, PR detection and estimated 1RM
- Plan page with starter programs (PPL, Upper/Lower, Full Body, 5x5) and a weekly schedule
- Month calendar with logged days and current streak
- Editing past workouts, bodyweight chart
- Email, Google and Apple sign-in, guest mode, Firestore sync
- Installable PWA with offline support and local reminders

## Next

- Pre-fill weight and reps from the last session
- JSON export / import of all data
- Goal line on the bodyweight chart, "add past workout" button
- Fallback images when an exercise has no picture
- Sunday / Monday week start option

## Later

- Move a session to another day, A/B/C rotation
- Body map (muscles worked per session, browse the library by muscle)
- Set types: warm-up, drop sets, timed sets, cardio; supersets
- RPE / RIR column, plate calculator
- Progression rules (linear, double progression, deload on stall)
- Analytics: 1RM curve, yearly heatmap, volume per muscle
- Progress photos
- Import from Strong / Hevy / FitNotes
- Split the single Firestore user document into subcollections so edits from two devices merge instead of overwriting
- Native app with Capacitor (Apple Health, Health Connect, watch) if the PWA stops being enough
