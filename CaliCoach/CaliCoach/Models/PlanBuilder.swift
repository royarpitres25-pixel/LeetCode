import Foundation

struct PlannedExercise: Identifiable, Hashable {
    let exerciseId: String
    let phase: WorkoutPhase
    let sets: Int
    let target: Int
    let rest: Int

    var id: String { "\(phase.rawValue)-\(exerciseId)" }
    var exercise: Exercise { ExerciseLibrary.get(exerciseId) }

    var detail: String {
        let ex = exercise
        let each = ex.type == .reps ? "\(target) reps" : Exercise.format(seconds: target)
        return sets > 1 ? "\(sets) × \(each)" : each
    }
}

struct WorkoutDay: Identifiable, Hashable {
    let id: Int
    let title: String
    let warmup: [PlannedExercise]
    let main: [PlannedExercise]
    let cooldown: [PlannedExercise]

    var allExercises: [PlannedExercise] { warmup + main + cooldown }
    var totalSets: Int { main.reduce(0) { $0 + $1.sets } }

    var estimatedMinutes: Int {
        let seconds = allExercises.reduce(0) { total, item in
            let work = item.exercise.type == .reps ? item.target * 3 : item.target
            return total + item.sets * (work + item.rest)
        }
        return max(10, Int((Double(seconds) / 60).rounded()))
    }
}

enum PlanBuilder {
    private typealias Item = (id: String, sets: Int, target: Int)

    private struct Blocks {
        let push: [Item]
        let pull: [Item]
        let legs: [Item]
        let core: [Item]
        let skills: [Item]
    }

    private static func blocks(for level: Level) -> Blocks {
        switch level {
        case .beginner:
            Blocks(
                push: [("incline_pushup", 3, 10), ("knee_pushup", 3, 8), ("bench_dip", 3, 8)],
                pull: [("australian_row", 3, 8), ("scapular_pull", 3, 8), ("negative_pullup", 3, 3), ("dead_hang", 3, 20)],
                legs: [("squat", 3, 15), ("lunge", 3, 10), ("glute_bridge", 3, 12)],
                core: [("plank", 3, 20), ("leg_raise", 3, 10), ("superman_hold", 3, 20), ("mountain_climber", 3, 20)],
                skills: [("dead_hang", 3, 25), ("pike_pushup", 3, 5), ("hollow_hold", 3, 15)]
            )
        case .intermediate:
            Blocks(
                push: [("pushup", 4, 12), ("dip", 3, 8), ("pike_pushup", 3, 8), ("diamond_pushup", 3, 8)],
                pull: [("pullup", 4, 5), ("australian_row", 3, 12), ("chinup", 3, 5), ("hanging_knee_raise", 3, 10)],
                legs: [("squat", 4, 25), ("lunge", 3, 16), ("glute_bridge", 3, 20)],
                core: [("hollow_hold", 3, 25), ("plank", 3, 45), ("leg_raise", 3, 15), ("mountain_climber", 3, 30)],
                skills: [("wall_handstand", 4, 25), ("skin_the_cat", 3, 3), ("tuck_back_lever", 3, 8)]
            )
        case .advanced:
            Blocks(
                push: [("pseudo_planche_pushup", 4, 10), ("dip", 4, 15), ("wall_hspu", 4, 5), ("archer_pushup", 3, 6)],
                pull: [("muscle_up", 4, 3), ("pullup", 4, 10), ("chinup", 3, 10), ("hanging_leg_raise", 3, 10)],
                legs: [("pistol_squat", 4, 5), ("lunge", 3, 20), ("squat", 3, 40)],
                core: [("l_sit", 4, 15), ("hollow_hold", 3, 45), ("hanging_leg_raise", 3, 10), ("plank", 3, 90)],
                skills: [("wall_handstand", 4, 45), ("tuck_front_lever", 4, 12), ("tuck_back_lever", 4, 12), ("skin_the_cat", 3, 5)]
            )
        }
    }

    static func build(level: Level, daysPerWeek: Int, progression: [String: Int]) -> [WorkoutDay] {
        let b = blocks(for: level)
        let rest = [60, 75, 90][level.rawValue]

        let templates: [(title: String, items: [Item], legs: Bool)]
        if daysPerWeek >= 5 {
            templates = [
                ("Push", b.push + Array(b.core.prefix(1)), false),
                ("Pull", b.pull + Array(b.core.dropFirst().prefix(1)), false),
                ("Legs & Core", b.legs + Array(b.core.prefix(3)), true),
                ("Skills", b.skills + Array(b.core.suffix(1)), false),
                ("Full Body", [b.push[0], b.pull[0], b.legs[0], b.core[0]], true),
            ]
        } else {
            templates = [
                ("Push & Core", b.push + Array(b.core.prefix(2)), false),
                ("Pull & Legs", Array(b.pull.prefix(3)) + Array(b.legs.prefix(2)), true),
                ("Full Body & Skills", [b.push[0], b.pull[0], b.legs[0]] + Array(b.skills.prefix(2)), true),
            ]
        }

        return templates.enumerated().map { index, t in
            var seen = Set<String>()
            let main = t.items.compactMap { item -> PlannedExercise? in
                guard seen.insert(item.id).inserted else { return nil }
                let ex = ExerciseLibrary.get(item.id)
                let target = item.target + (progression[item.id] ?? 0) * ex.progressionStep
                return PlannedExercise(exerciseId: item.id, phase: .main, sets: item.sets, target: target, rest: rest)
            }
            return WorkoutDay(id: index, title: t.title, warmup: warmup(legs: t.legs), main: main, cooldown: cooldown(legs: t.legs))
        }
    }

    private static func warmup(legs: Bool) -> [PlannedExercise] {
        var items: [(String, Int)] = [("jumping_jacks", 30), ("arm_circles", 30), ("shoulder_rotation", 30), ("wrist_circles", 20), ("cat_cow", 30)]
        if legs { items += [("leg_swings", 30), ("high_knees", 20)] }
        return items.map { PlannedExercise(exerciseId: $0.0, phase: .warmup, sets: 1, target: $0.1, rest: 10) }
    }

    private static func cooldown(legs: Bool) -> [PlannedExercise] {
        var items: [(String, Int)] = [("forward_fold", 30), ("child_pose", 30)]
        if legs { items.append(("quad_stretch", 30)) }
        return items.map { PlannedExercise(exerciseId: $0.0, phase: .cooldown, sets: 1, target: $0.1, rest: 5) }
    }
}
