import Foundation

/// Joins edits made on this phone with edits made on another device.
nonisolated extension AppState {
    /// - Parameters:
    ///   - base: the last cloud copy this phone saw.
    ///   - local: `base` plus the edits made on this phone.
    ///   - remote: what the cloud holds now.
    ///
    /// Workouts, routines and weigh-ins are compared one by one, so an old copy cannot
    /// bring back or remove records it did not change. When both sides changed the same
    /// thing, this phone wins. An edit wins over a deletion.
    static func merged(base: AppState, local: AppState, remote: AppState) -> AppState {
        if local == base { return remote }
        if remote == base { return local }

        let history = mergedRecords(base: base.history, local: local.history, remote: remote.history)
        let weighIns = mergedRecords(base: base.bodyweightLog, local: local.bodyweightLog, remote: remote.bodyweightLog)
        var result = AppState(
            profile: mergedProfile(base: base.profile, local: local.profile, remote: remote.profile),
            history: history.sorted { date($0.date) > date($1.date) },
            activeWorkout: changed(base.activeWorkout, local.activeWorkout, remote.activeWorkout),
            templates: mergedRecords(base: base.templates, local: local.templates, remote: remote.templates),
            bodyweightLog: weighIns.sorted { date($0.date) < date($1.date) },
            program: changed(base.program, local.program, remote.program)
        )
        // Finished on one device while the other one still had it open.
        if let active = result.activeWorkout, active.isEditingPast != true, history.contains(where: { $0.id == active.id }) {
            result.activeWorkout = nil
        }
        return result
    }

    /// The local value when it was edited here, else the cloud's.
    private static func changed<Value: Equatable>(_ base: Value, _ local: Value, _ remote: Value) -> Value {
        local == base ? remote : local
    }

    private static func date(_ text: String) -> Date {
        ISODate.date(from: text) ?? .distantPast
    }

    private static func mergedRecords<Record: Identifiable & Equatable>(base: [Record], local: [Record], remote: [Record]) -> [Record] {
        let old = byID(base), mine = byID(local), theirs = byID(remote)
        // Keeps this phone's order only when the list was reordered, added to or cut here.
        let first = local.map(\.id) == base.map(\.id) ? remote : local
        let second = local.map(\.id) == base.map(\.id) ? local : remote
        var seen = Set<Record.ID>()
        return (first + second).map(\.id).filter { seen.insert($0).inserted }.compactMap { id in
            let kept = changed(old[id], mine[id], theirs[id])
            // Deleted here, but edited on the other device since: keep the edit.
            if kept == nil, let edited = theirs[id], edited != old[id] { return edited }
            // Edited here, deleted there: `kept` is already the edit.
            return kept
        }
    }

    private static func byID<Record: Identifiable>(_ records: [Record]) -> [Record.ID: Record] {
        Dictionary(records.map { ($0.id, $0) }) { first, _ in first }
    }

    private static func mergedProfile(base: UserProfile?, local: UserProfile?, remote: UserProfile?) -> UserProfile? {
        guard let base, let local, let remote else { return changed(base, local, remote) }
        return UserProfile(
            name: changed(base.name, local.name, remote.name),
            age: changed(base.age, local.age, remote.age),
            height: changed(base.height, local.height, remote.height),
            weight: changed(base.weight, local.weight, remote.weight),
            goalWeight: changed(base.goalWeight, local.goalWeight, remote.goalWeight),
            preferredWorkoutTime: changed(base.preferredWorkoutTime, local.preferredWorkoutTime, remote.preferredWorkoutTime),
            weightPace: changed(base.weightPace, local.weightPace, remote.weightPace)
        )
    }
}
