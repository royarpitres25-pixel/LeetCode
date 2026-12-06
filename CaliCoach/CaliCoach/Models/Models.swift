import Foundation

enum Gender: String, Codable, CaseIterable, Identifiable {
    case male, female
    var id: String { rawValue }
    var label: String { self == .male ? "Male" : "Female" }
}

enum Level: Int, Codable, CaseIterable, Identifiable, Comparable {
    case beginner, intermediate, advanced

    var id: Int { rawValue }
    var label: String {
        switch self {
        case .beginner: "Beginner"
        case .intermediate: "Intermediate"
        case .advanced: "Advanced"
        }
    }
    var summary: String {
        switch self {
        case .beginner: "Build the foundations: controlled push-ups, rows, squats and core holds."
        case .intermediate: "Solid basics. Time for pull-ups, dips and your first skills like skin the cat."
        case .advanced: "Strong base. Your plan focuses on levers, handstand work and muscle-ups."
        }
    }
    var next: Level? { Level(rawValue: rawValue + 1) }
    static func < (lhs: Level, rhs: Level) -> Bool { lhs.rawValue < rhs.rawValue }
}

enum Skill: String, Codable, CaseIterable, Identifiable {
    case deadHang, crowPose, skinTheCat, lSit, wallHandstand, pistolSquat, tuckFrontLever
    case backLever, frontLever, muscleUp, handstand, humanFlag, planche

    var id: String { rawValue }
    var label: String {
        switch self {
        case .deadHang: "60s Dead Hang"
        case .crowPose: "Crow Pose"
        case .skinTheCat: "Skin the Cat"
        case .lSit: "L-Sit"
        case .wallHandstand: "Wall Handstand"
        case .pistolSquat: "Pistol Squat"
        case .tuckFrontLever: "Tuck Front Lever"
        case .backLever: "Back Lever"
        case .frontLever: "Front Lever"
        case .muscleUp: "Muscle-up"
        case .handstand: "Freestanding Handstand"
        case .humanFlag: "Human Flag"
        case .planche: "Tuck Planche"
        }
    }
    var points: Int {
        switch self {
        case .deadHang, .crowPose: 1
        case .skinTheCat, .lSit, .wallHandstand, .pistolSquat, .tuckFrontLever: 2
        case .backLever, .frontLever, .muscleUp, .handstand, .humanFlag, .planche: 3
        }
    }
    var tier: Level { Level(rawValue: points - 1) ?? .beginner }
}

struct Assessment: Codable, Equatable {
    var pushups = 0
    var pullups = 0
    var dips = 0
    var squats = 0
    var plankSeconds = 0
    var skills: Set<Skill> = []

    static let maxScore = 20

    var score: Int {
        func band(_ value: Int, _ steps: [Int]) -> Int { steps.filter { value >= $0 }.count }
        let strength = band(pushups, [10, 25, 40]) + band(pullups, [1, 5, 12]) + band(dips, [5, 15, 25])
            + band(squats, [20, 40]) + band(plankSeconds, [30, 60, 120])
        return strength + min(6, skills.reduce(0) { $0 + $1.points })
    }

    var level: Level { score >= 13 ? .advanced : score >= 6 ? .intermediate : .beginner }
}

struct WorkoutSchedule: Codable, Equatable {
    var daysPerWeek = 3
    /// Calendar weekday numbers (1 = Sunday … 7 = Saturday).
    var weekdays: [Int] = [2, 4, 6]

    static func defaults(for days: Int) -> WorkoutSchedule {
        WorkoutSchedule(daysPerWeek: days, weekdays: days >= 5 ? [2, 3, 4, 5, 6] : [2, 4, 6])
    }
}

struct ReminderSettings: Codable, Equatable {
    var workoutEnabled = false
    var workoutHour = 18
    var workoutMinute = 0
    var weighInEnabled = false
    var weighInWeekday = 1
    var weighInHour = 8
    var weighInMinute = 0
}

struct UserProfile: Codable, Equatable {
    var name = ""
    var gender: Gender = .male
    var heightCm: Double = 170
    var weightKg: Double = 70
    var level: Level = .beginner
    var assessment = Assessment()
    var schedule = WorkoutSchedule()
    var reminders = ReminderSettings()
    var createdAt = Date()

    var bmi: Double { BMI.value(heightCm: heightCm, weightKg: weightKg) }
}

enum BMI {
    static func value(heightCm: Double, weightKg: Double) -> Double {
        let m = heightCm / 100
        return m > 0 ? weightKg / (m * m) : 0
    }
    static func category(_ bmi: Double) -> String {
        switch bmi {
        case ..<18.5: "Underweight"
        case ..<25: "Healthy"
        case ..<30: "Overweight"
        default: "Obese"
        }
    }
}

struct MeasurementEntry: Codable, Identifiable, Equatable {
    var id = UUID()
    var date: Date
    var weightKg: Double
    var heightCm: Double
}

enum WorkoutPhase: String, Codable {
    case warmup, main, cooldown
    var title: String {
        switch self {
        case .warmup: "Warm Up"
        case .main: "Main Workout"
        case .cooldown: "Cool Down"
        }
    }
}

struct SetLog: Codable, Identifiable, Equatable {
    var id = UUID()
    var exerciseId: String
    var phase: WorkoutPhase
    var setNumber: Int
    var target: Int
    /// Reps for rep exercises, seconds for timed exercises.
    var value: Int
    var skipped: Bool
}

struct WorkoutLog: Codable, Identifiable, Equatable {
    var id = UUID()
    var date: Date
    var dayTitle: String
    var durationSeconds: Int
    var sets: [SetLog]
    var isAssessment = false
}

struct AppData: Codable {
    var profile: UserProfile?
    var measurements: [MeasurementEntry] = []
    var logs: [WorkoutLog] = []
    /// How many times each exercise's target has been bumped after hitting every set.
    var progression: [String: Int] = [:]
}

enum Weekday {
    static let mondayFirst = [2, 3, 4, 5, 6, 7, 1]
    static func order(_ weekday: Int) -> Int { (weekday + 5) % 7 }
    static func name(_ weekday: Int) -> String { Calendar.current.weekdaySymbols[weekday - 1] }
    static func short(_ weekday: Int) -> String { Calendar.current.shortWeekdaySymbols[weekday - 1] }
}

func clockString(_ seconds: Int) -> String {
    String(format: "%d:%02d", max(0, seconds) / 60, max(0, seconds) % 60)
}
