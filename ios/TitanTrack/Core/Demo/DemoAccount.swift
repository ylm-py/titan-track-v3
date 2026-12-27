#if DEBUG && targetEnvironment(simulator)
import Foundation

/// A made-up lifter for testing without a real account. Compiled only into debug builds
/// for the simulator, so it cannot exist in an app installed on a phone.
///
/// Dates count back from today, so the charts always look recent. The same workouts are
/// in `frontend/dev/demoAccount.ts`: change both.
nonisolated enum DemoAccount {
    static let uid = "demo"
    static let email = "demo@titantrack.local"

    /// Some weights are odd on purpose (28.1, 41.3): their sums are not exact in binary,
    /// which is what puts 4002.0000000005 on a chart when a number is not rounded.
    ///
    /// The row reaches its target, so the app suggests more weight. The pushdown is stuck,
    /// so it suggests less.
    static let exercises = [
        DemoExercise(id: "0025", name: "barbell bench press", muscleGroup: "Chest", target: "pectorals", secondary: ["triceps", "shoulders"], equipment: "barbell", startWeight: 41.3, weeklyStep: 1.2, reps: 8, hasWarmup: true),
        DemoExercise(id: "0861", name: "cable seated row", muscleGroup: "Back", target: "upper back", secondary: ["biceps", "forearms"], equipment: "cable", startWeight: 45, weeklyStep: 2.5, reps: 10, drop: 0),
        DemoExercise(id: "0603", name: "lever shoulder press", muscleGroup: "Shoulders", target: "delts", secondary: ["triceps", "chest"], equipment: "leverage machine", startWeight: 28.1, weeklyStep: 1.1, reps: 10),
        DemoExercise(id: "0201", name: "cable pushdown", muscleGroup: "Arms", target: "triceps", secondary: ["forearms"], equipment: "cable", startWeight: 20, weeklyStep: 0, reps: 12),
        DemoExercise(id: "0031", name: "barbell curl", muscleGroup: "Arms", target: "biceps", secondary: ["forearms"], equipment: "barbell", startWeight: 22.3, weeklyStep: 0.7, reps: 10),
        DemoExercise(id: "0739", name: "sled 45° leg press", muscleGroup: "Legs", target: "glutes", secondary: ["quadriceps", "hamstrings", "calves"], equipment: "sled machine", startWeight: 110, weeklyStep: 7.5, reps: 10),
        DemoExercise(id: "0599", name: "lever seated leg curl", muscleGroup: "Legs", target: "hamstrings", secondary: ["calves"], equipment: "leverage machine", startWeight: 41.3, weeklyStep: 1.3, reps: 11),
        DemoExercise(id: "0585", name: "lever leg extension", muscleGroup: "Legs", target: "quads", secondary: ["hamstrings"], equipment: "leverage machine", startWeight: 37.4, weeklyStep: 1.6, reps: 12),
        DemoExercise(id: "0605", name: "lever standing calf raise", muscleGroup: "Legs", target: "calves", secondary: ["soleus", "ankle stabilizers"], equipment: "leverage machine", startWeight: 60, weeklyStep: 2.5, reps: 12),
        DemoExercise(id: "0175", name: "cable kneeling crunch", muscleGroup: "Core", target: "abs", secondary: ["obliques"], equipment: "cable", startWeight: 25, weeklyStep: 1.5, reps: 12),
        DemoExercise(id: "0652", name: "pull-up", muscleGroup: "Back", target: "lats", secondary: ["biceps", "forearms"], equipment: "body weight", startWeight: 0, weeklyStep: 0, reps: 6),
        DemoExercise(id: "0150", name: "cable bar lateral pulldown", muscleGroup: "Back", target: "lats", secondary: ["biceps", "rhomboids", "rear deltoids"], equipment: "cable", startWeight: 42.6, weeklyStep: 1.4, reps: 10),
        DemoExercise(id: "0334", name: "dumbbell lateral raise", muscleGroup: "Shoulders", target: "delts", secondary: ["traps"], equipment: "dumbbell", startWeight: 7.1, weeklyStep: 0.3, reps: 14),
        DemoExercise(id: "0313", name: "dumbbell hammer curl", muscleGroup: "Arms", target: "biceps", secondary: ["forearms"], equipment: "dumbbell", startWeight: 10, weeklyStep: 0.5, reps: 10),
    ]

    private static let routines: [(id: String, name: String, exerciseIDs: [String])] = [
        ("tpl_demo_upper_a", "Demo · Upper A", ["0025", "0861", "0603", "0201", "0031"]),
        ("tpl_demo_lower", "Demo · Lower", ["0739", "0599", "0585", "0605", "0175"]),
        ("tpl_demo_upper_b", "Demo · Upper B", ["0652", "0150", "0334", "0313"]),
    ]

    /// Days before today, oldest first. Two workouts share a day; today is still open.
    private static let workoutDays = [32, 30, 28, 25, 23, 21, 18, 16, 14, 11, 9, 7, 4, 2, 2]
    private static let weighIns: [(daysAgo: Int, weight: Double)] = [(33, 68.35), (26, 68.9), (20, 69.15), (12, 69.7), (6, 69.55), (1, 70.2)]

    static var catalog: [Exercise] {
        exercises.map {
            Exercise(id: $0.id, name: $0.name, muscleGroup: $0.muscleGroup, category: $0.muscleGroup.lowercased(), equipment: $0.equipment, target: $0.target, secondaryMuscles: $0.secondary, steps: ["Demo exercise: no steps."])
        }
    }

    static func state(today: Date = .now) -> AppState {
        let history = workoutDays.enumerated().map { index, daysAgo in
            workout(number: index, daysAgo: daysAgo, today: today)
        }
        return AppState(
            profile: UserProfile(name: "Demo Lifter", age: 30, height: 178, weight: 70.2, goalWeight: 75, weightPace: .gain),
            history: history.reversed(),
            templates: routines.map(template),
            bodyweightLog: weighIns.enumerated().map { index, entry in
                BodyweightEntry(id: "bw_demo_\(index)", date: date(daysAgo: entry.daysAgo, hour: 8, today: today), weight: entry.weight)
            },
            program: program(today: today)
        )
    }

    private static func workout(number: Int, daysAgo: Int, today: Date) -> WorkoutSession {
        let routine = routines[number % routines.count]
        let week = Double(number / routines.count)
        let isLatest = number == workoutDays.count - 1
        let logged = routine.exerciseIDs.compactMap { id in exercises.first { $0.id == id } }.enumerated().map { position, exercise in
            let weight = exercise.startWeight + exercise.weeklyStep * week
            var sets = [exercise.reps, exercise.reps, exercise.reps - exercise.drop].enumerated().map { set, reps in
                WorkoutSet(id: "set_demo_\(number)_\(position)_\(set)", reps: reps, weight: weight, completed: true)
            }
            if exercise.hasWarmup {
                sets.insert(WorkoutSet(id: "set_demo_\(number)_\(position)_warmup", reps: 10, weight: 20, completed: true, warmup: true), at: 0)
            }
            if isLatest, position == 0 {
                // One failed set, to check that it never counts.
                sets.append(WorkoutSet(id: "set_demo_missed", reps: 0, weight: weight, completed: true, missed: true))
            }
            return LoggedExercise(
                id: "le_demo_\(number)_\(position)",
                exerciseId: exercise.id,
                name: exercise.name,
                // The first workout is like an old log: its groups come from the catalog.
                muscleGroup: number == 0 ? nil : exercise.muscleGroup,
                sets: sets
            )
        }
        return WorkoutSession(
            id: "ws_demo_\(number)",
            date: date(daysAgo: daysAgo, hour: isLatest ? 19 : 17, today: today),
            name: routine.name,
            exercises: logged,
            durationMinutes: 52 + number
        )
    }

    /// Two exercises have a backup for when the machine is taken.
    private static func backup(for id: String) -> BackupExercise? {
        let backups = ["0861": "0150", "0031": "0313"]
        return exercises.first { $0.id == backups[id] }.map {
            BackupExercise(exerciseId: $0.id, name: $0.name, muscleGroup: $0.muscleGroup)
        }
    }

    private static func template(id: String, name: String, exerciseIDs: [String]) -> WorkoutTemplate {
        WorkoutTemplate(
            id: id,
            name: name,
            exercises: exerciseIDs.compactMap { id in exercises.first { $0.id == id } }.map {
                TemplateExercise(exerciseId: $0.id, name: $0.name, muscleGroup: $0.muscleGroup, targetSets: 3, target: ExerciseTarget(reps: "\($0.reps - 2)–\($0.reps)", restSeconds: 90), backup: backup(for: $0.id))
            }
        )
    }

    /// Today, in 2 days and in 4 days, so the home screen always has a routine to start.
    private static func program(today: Date) -> Program {
        var program = Program.empty(named: "Demo plan")
        for (index, routine) in routines.enumerated() {
            let weekday = (WorkoutHistory.weekday(of: today) + index * 2) % 7
            program.days[weekday] = ProgramDay(weekday: weekday, templateId: routine.id, label: routine.name)
        }
        return program
    }

    private static func date(daysAgo: Int, hour: Int, today: Date) -> String {
        let calendar = Calendar.current
        let day = calendar.date(byAdding: .day, value: -daysAgo, to: calendar.startOfDay(for: today)) ?? today
        return ISODate.string(from: day.addingTimeInterval(Double(hour) * 3600))
    }
}
#endif
