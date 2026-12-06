import SwiftUI

struct Stopwatch {
    private(set) var accumulated: TimeInterval = 0
    private(set) var startedAt: Date?

    mutating func start(_ now: Date = .now) {
        if startedAt == nil { startedAt = now }
    }

    mutating func pause(_ now: Date = .now) {
        if let s = startedAt {
            accumulated += now.timeIntervalSince(s)
            startedAt = nil
        }
    }

    mutating func reset() {
        accumulated = 0
        startedAt = nil
    }

    func elapsed(at now: Date = .now) -> TimeInterval {
        accumulated + (startedAt.map { now.timeIntervalSince($0) } ?? 0)
    }
}

@MainActor
final class WorkoutSession: ObservableObject {
    enum Step {
        case exercise(PlannedExercise, set: Int)
        case rest(seconds: Int, phase: WorkoutPhase, label: String)
    }

    let day: WorkoutDay
    let gender: Gender
    let steps: [Step]
    let totalExerciseSteps: Int
    let startedAt = Date()

    @Published private(set) var index = 0
    @Published private(set) var clock = Stopwatch()
    @Published private(set) var isPaused = false
    @Published private(set) var reps = 0
    @Published private(set) var extraRest = 0
    @Published private(set) var pendingValue: Int?
    @Published private(set) var isFinished = false
    @Published private(set) var completedExercises = 0

    private(set) var logs: [SetLog] = []
    private var targetReached = false
    private var lastBeep: Int?
    private var endedAt: Date?

    init(day: WorkoutDay, gender: Gender) {
        self.day = day
        self.gender = gender
        let steps = Self.makeSteps(day)
        self.steps = steps
        totalExerciseSteps = steps.filter {
            if case .exercise = $0 { return true }
            return false
        }.count
        clock.start()
    }

    private static func makeSteps(_ day: WorkoutDay) -> [Step] {
        var steps: [Step] = [.rest(seconds: 10, phase: .warmup, label: "Get Ready")]
        func add(_ items: [PlannedExercise]) {
            for item in items {
                for set in 1...item.sets {
                    steps.append(.exercise(item, set: set))
                    steps.append(.rest(seconds: item.rest, phase: item.phase, label: "Break"))
                }
            }
        }
        add(day.warmup)
        if !day.main.isEmpty {
            steps.removeLast()
            steps.append(.rest(seconds: 30, phase: .main, label: "Get Ready"))
        }
        add(day.main)
        if !day.cooldown.isEmpty {
            steps.removeLast()
            steps.append(.rest(seconds: 20, phase: .cooldown, label: "Get Ready"))
        }
        add(day.cooldown)
        if case .rest = steps.last { steps.removeLast() }
        return steps
    }

    var step: Step { steps[min(index, steps.count - 1)] }
    var progress: Double { Double(completedExercises) / Double(max(1, totalExerciseSteps)) }

    var upcoming: (item: PlannedExercise, set: Int)? {
        guard index + 1 < steps.count else { return nil }
        for s in steps[(index + 1)...] {
            if case .exercise(let item, let set) = s { return (item, set) }
        }
        return nil
    }

    // MARK: Ticking

    func tick() {
        guard !isFinished, !isPaused, pendingValue == nil else { return }
        let t = clock.elapsed()
        switch step {
        case .exercise(let item, _):
            let ex = item.exercise
            if ex.type == .reps {
                let count = Int(t / ex.animation.clip.cycle)
                if count != reps {
                    reps = count
                    Haptics.light()
                }
            } else {
                let remaining = Double(item.target) - t
                beepIfNeeded(remaining)
                if remaining <= 0 && !targetReached {
                    targetReached = true
                    Haptics.success()
                    if item.phase != .main { record(item, value: item.target) }
                }
            }
        case .rest(let seconds, _, _):
            let remaining = Double(seconds + extraRest) - t
            beepIfNeeded(remaining)
            if remaining <= 0 {
                Haptics.success()
                advance()
            }
        }
    }

    private func beepIfNeeded(_ remaining: Double) {
        let second = Int(ceil(remaining))
        if (1...3).contains(second) && second != lastBeep {
            lastBeep = second
            Haptics.beep()
        }
    }

    // MARK: Controls

    func togglePause() {
        isPaused.toggle()
        if isPaused { clock.pause() } else { clock.start() }
    }

    func addTenSeconds() { extraRest += 10 }

    func done() {
        guard case .exercise(let item, _) = step else { return }
        let ex = item.exercise
        let value = ex.type == .reps ? (reps > 0 ? reps : item.target) : Int(clock.elapsed().rounded())
        if item.phase == .main {
            clock.pause()
            pendingValue = value
        } else {
            record(item, value: value)
        }
    }

    func confirm(_ value: Int) {
        guard case .exercise(let item, _) = step, pendingValue != nil else { return }
        pendingValue = nil
        record(item, value: value)
    }

    func cancelConfirm() {
        guard pendingValue != nil else { return }
        pendingValue = nil
        if !isPaused { clock.start() }
    }

    func skip() {
        switch step {
        case .exercise(let item, let set):
            logs.append(SetLog(exerciseId: item.exerciseId, phase: item.phase, setNumber: set, target: item.target, value: 0, skipped: true))
            completedExercises += 1
            advance()
            if case .rest(_, _, let label) = step, label == "Break", !isFinished { advance() }
        case .rest:
            advance()
        }
    }

    func finish() {
        guard !isFinished else { return }
        clock.pause()
        endedAt = .now
        isFinished = true
    }

    func makeLog() -> WorkoutLog {
        WorkoutLog(date: startedAt, dayTitle: day.title,
                   durationSeconds: Int((endedAt ?? .now).timeIntervalSince(startedAt)), sets: logs)
    }

    private func record(_ item: PlannedExercise, value: Int) {
        guard case .exercise(_, let set) = step else { return }
        logs.append(SetLog(exerciseId: item.exerciseId, phase: item.phase, setNumber: set, target: item.target, value: value, skipped: false))
        completedExercises += 1
        advance()
    }

    private func advance() {
        clock.reset()
        reps = 0
        extraRest = 0
        targetReached = false
        lastBeep = nil
        guard index + 1 < steps.count else {
            finish()
            return
        }
        index += 1
        isPaused = false
        clock.start()
    }
}
