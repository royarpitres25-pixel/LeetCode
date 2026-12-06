import Foundation

enum MeasureType: String, Codable {
    case reps, time
}

struct Exercise: Identifiable {
    let id: String
    let name: String
    let type: MeasureType
    let animation: AnimationKind
    let difficulty: Level
    /// Personal-best value at which you count as intermediate / advanced on this exercise.
    let intermediateAt: Int
    let advancedAt: Int
    let cue: String
    var isMobility = false

    var unit: String { type == .reps ? "reps" : "sec" }

    /// YouTube search for form tutorials of this exercise. A search (not a fixed video) never goes stale.
    var demoURL: URL {
        var c = URLComponents(string: "https://www.youtube.com/results")!
        c.queryItems = [URLQueryItem(name: "search_query", value: "\(name) proper form tutorial")]
        return c.url!
    }
    /// How much the target grows each time you hit every set.
    var progressionStep: Int { type == .reps ? 1 : 5 }

    func level(for best: Int) -> Level {
        best >= advancedAt ? .advanced : best >= intermediateAt ? .intermediate : .beginner
    }

    func format(_ value: Int) -> String {
        type == .reps ? "\(value) reps" : Exercise.format(seconds: value)
    }

    static func format(seconds: Int) -> String {
        seconds >= 60 ? clockString(seconds) : "\(seconds)s"
    }
}

enum ExerciseLibrary {
    private static func mobility(_ id: String, _ name: String, _ anim: AnimationKind, _ cue: String) -> Exercise {
        Exercise(id: id, name: name, type: .time, animation: anim, difficulty: .beginner,
                 intermediateAt: .max, advancedAt: .max, cue: cue, isMobility: true)
    }

    static let all: [Exercise] = [
        // Warm-up
        mobility("jumping_jacks", "Jumping Jacks", .jumpingJacks, "Land softly and bring your arms all the way overhead."),
        mobility("arm_circles", "Arm Circles", .armCircles, "Big, controlled circles. Keep your core tight."),
        mobility("shoulder_rotation", "Shoulder Rotation", .shoulderRotation, "Fingertips near your shoulders, draw big circles with the elbows."),
        mobility("wrist_circles", "Wrist Circles", .wristCircles, "Roll the wrists slowly in both directions."),
        mobility("cat_cow", "Cat–Cow", .catCow, "Round your spine up, then let it sag while you lift your head."),
        mobility("leg_swings", "Leg Swings", .legSwings, "Swing from the hip, keep the standing leg straight."),
        mobility("high_knees", "High Knees", .highKnees, "Drive the knees to hip height, stay on the balls of your feet."),
        // Cool-down
        mobility("forward_fold", "Forward Fold", .forwardFold, "Soft knees, let your head and arms hang heavy."),
        mobility("child_pose", "Child's Pose", .childPose, "Sit back on your heels and reach long through the arms."),
        mobility("quad_stretch", "Quad Stretch", .quadStretch, "Pull the heel to your glute and keep the knees together."),

        // Push
        Exercise(id: "knee_pushup", name: "Knee Push-ups", type: .reps, animation: .kneePushup, difficulty: .beginner,
                 intermediateAt: 20, advancedAt: 40, cue: "Straight line from knees to head, chest to the floor."),
        Exercise(id: "incline_pushup", name: "Incline Push-ups", type: .reps, animation: .inclinePushup, difficulty: .beginner,
                 intermediateAt: 20, advancedAt: 40, cue: "Hands on a bench, body straight, lower the chest to the edge."),
        Exercise(id: "pushup", name: "Push-ups", type: .reps, animation: .pushup, difficulty: .intermediate,
                 intermediateAt: 15, advancedAt: 35, cue: "Elbows at 45°, squeeze glutes, full range of motion."),
        Exercise(id: "diamond_pushup", name: "Diamond Push-ups", type: .reps, animation: .pushup, difficulty: .intermediate,
                 intermediateAt: 10, advancedAt: 25, cue: "Hands together under the chest, elbows tucked."),
        Exercise(id: "archer_pushup", name: "Archer Push-ups", type: .reps, animation: .pushup, difficulty: .advanced,
                 intermediateAt: 6, advancedAt: 12, cue: "Wide hands, shift onto one arm while the other stays straight."),
        Exercise(id: "pseudo_planche_pushup", name: "Pseudo Planche Push-ups", type: .reps, animation: .pushup, difficulty: .advanced,
                 intermediateAt: 8, advancedAt: 15, cue: "Hands by the hips, lean forward past your hands."),
        Exercise(id: "bench_dip", name: "Bench Dips", type: .reps, animation: .benchDips, difficulty: .beginner,
                 intermediateAt: 15, advancedAt: 30, cue: "Hips close to the bench, lower until elbows reach 90°."),
        Exercise(id: "dip", name: "Dips", type: .reps, animation: .dips, difficulty: .intermediate,
                 intermediateAt: 8, advancedAt: 20, cue: "Lean slightly forward, shoulders down, lock out at the top."),
        Exercise(id: "pike_pushup", name: "Pike Push-ups", type: .reps, animation: .pikePushup, difficulty: .intermediate,
                 intermediateAt: 8, advancedAt: 15, cue: "Hips high, lower the top of your head between your hands."),
        Exercise(id: "wall_hspu", name: "Wall Handstand Push-ups", type: .reps, animation: .handstandPushup, difficulty: .advanced,
                 intermediateAt: 3, advancedAt: 8, cue: "Back to the wall, lower slowly, press to full lockout."),

        // Pull
        Exercise(id: "dead_hang", name: "Dead Hang", type: .time, animation: .deadHang, difficulty: .beginner,
                 intermediateAt: 30, advancedAt: 60, cue: "Full grip, relax the body, breathe."),
        Exercise(id: "scapular_pull", name: "Scapular Pulls", type: .reps, animation: .scapularPull, difficulty: .beginner,
                 intermediateAt: 10, advancedAt: 15, cue: "Arms straight, pull the shoulder blades down and back."),
        Exercise(id: "australian_row", name: "Australian Rows", type: .reps, animation: .australianRow, difficulty: .beginner,
                 intermediateAt: 12, advancedAt: 25, cue: "Body straight, pull your chest to the bar."),
        Exercise(id: "negative_pullup", name: "Negative Pull-ups", type: .reps, animation: .pullup, difficulty: .beginner,
                 intermediateAt: 5, advancedAt: 10, cue: "Jump to the top, lower yourself over 3–5 seconds."),
        Exercise(id: "pullup", name: "Pull-ups", type: .reps, animation: .pullup, difficulty: .intermediate,
                 intermediateAt: 5, advancedAt: 12, cue: "Dead hang start, chin over the bar, no swinging."),
        Exercise(id: "chinup", name: "Chin-ups", type: .reps, animation: .pullup, difficulty: .intermediate,
                 intermediateAt: 6, advancedAt: 14, cue: "Palms facing you, drive elbows to your ribs."),
        Exercise(id: "muscle_up", name: "Muscle-ups", type: .reps, animation: .muscleUp, difficulty: .advanced,
                 intermediateAt: 1, advancedAt: 5, cue: "Explosive pull to the chest, lean over the bar, press out."),
        Exercise(id: "hanging_knee_raise", name: "Hanging Knee Raises", type: .reps, animation: .hangingKneeRaise, difficulty: .intermediate,
                 intermediateAt: 10, advancedAt: 20, cue: "Knees to chest, control the way down, no swinging."),
        Exercise(id: "hanging_leg_raise", name: "Hanging Leg Raises", type: .reps, animation: .hangingLegRaise, difficulty: .advanced,
                 intermediateAt: 8, advancedAt: 15, cue: "Straight legs up to hip height or higher."),

        // Legs
        Exercise(id: "squat", name: "Squats", type: .reps, animation: .squat, difficulty: .beginner,
                 intermediateAt: 25, advancedAt: 50, cue: "Chest up, knees track the toes, hips below the knees."),
        Exercise(id: "lunge", name: "Lunges", type: .reps, animation: .lunge, difficulty: .beginner,
                 intermediateAt: 16, advancedAt: 30, cue: "Long step, back knee just above the floor."),
        Exercise(id: "glute_bridge", name: "Glute Bridges", type: .reps, animation: .gluteBridge, difficulty: .beginner,
                 intermediateAt: 15, advancedAt: 30, cue: "Drive through the heels, squeeze the glutes at the top."),
        Exercise(id: "pistol_squat", name: "Pistol Squats", type: .reps, animation: .pistolSquat, difficulty: .advanced,
                 intermediateAt: 3, advancedAt: 8, cue: "One leg out front, sit all the way down with control."),

        // Core
        Exercise(id: "plank", name: "Plank", type: .time, animation: .plank, difficulty: .beginner,
                 intermediateAt: 45, advancedAt: 120, cue: "Elbows under shoulders, straight line, squeeze everything."),
        Exercise(id: "leg_raise", name: "Lying Leg Raises", type: .reps, animation: .legRaise, difficulty: .beginner,
                 intermediateAt: 12, advancedAt: 25, cue: "Lower back pressed down, lower the legs slowly."),
        Exercise(id: "superman_hold", name: "Superman Hold", type: .time, animation: .supermanHold, difficulty: .beginner,
                 intermediateAt: 30, advancedAt: 60, cue: "Lift chest, arms and legs, keep your neck long."),
        Exercise(id: "mountain_climber", name: "Mountain Climbers", type: .time, animation: .mountainClimber, difficulty: .beginner,
                 intermediateAt: 30, advancedAt: 60, cue: "Hips low, drive the knees fast toward the chest."),
        Exercise(id: "hollow_hold", name: "Hollow Body Hold", type: .time, animation: .hollowHold, difficulty: .intermediate,
                 intermediateAt: 20, advancedAt: 45, cue: "Lower back glued to the floor, arms and legs long."),
        Exercise(id: "l_sit", name: "L-Sit", type: .time, animation: .lSit, difficulty: .advanced,
                 intermediateAt: 10, advancedAt: 25, cue: "Push the floor away, legs straight and level."),

        // Skills
        Exercise(id: "wall_handstand", name: "Wall Handstand", type: .time, animation: .handstand, difficulty: .intermediate,
                 intermediateAt: 20, advancedAt: 60, cue: "Stack hands, shoulders and hips. Push tall through the floor."),
        Exercise(id: "skin_the_cat", name: "Skin the Cat", type: .reps, animation: .skinTheCat, difficulty: .intermediate,
                 intermediateAt: 3, advancedAt: 6, cue: "Tuck through your arms, rotate into German hang, return slowly."),
        Exercise(id: "tuck_front_lever", name: "Tuck Front Lever", type: .time, animation: .tuckFrontLever, difficulty: .advanced,
                 intermediateAt: 8, advancedAt: 20, cue: "Arms straight, pull the bar to your hips, back flat."),
        Exercise(id: "tuck_back_lever", name: "Tuck Back Lever", type: .time, animation: .tuckBackLever, difficulty: .intermediate,
                 intermediateAt: 8, advancedAt: 20, cue: "Arms straight behind you, chest down, knees tucked."),
    ]

    static let byId: [String: Exercise] = Dictionary(uniqueKeysWithValues: all.map { ($0.id, $0) })

    static func get(_ id: String) -> Exercise {
        guard let exercise = byId[id] else { fatalError("Unknown exercise \(id)") }
        return exercise
    }
}
