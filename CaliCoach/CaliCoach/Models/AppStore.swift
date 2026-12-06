import SwiftUI
import UIKit

struct ChartPoint: Identifiable {
    let date: Date
    let value: Double
    var id: Date { date }
}

struct PersonalRecord: Identifiable {
    let exerciseId: String
    let value: Int
    let previous: Int?
    var id: String { exerciseId }
}

@MainActor
final class AppStore: ObservableObject {
    @Published private(set) var data = AppData()
    @Published private(set) var photo: UIImage?

    private let dataURL: URL
    private let photoURL: URL

    init() {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        dataURL = docs.appendingPathComponent("calicoach.json")
        photoURL = docs.appendingPathComponent("profile.jpg")
        if let raw = try? Data(contentsOf: dataURL), let decoded = try? JSONDecoder().decode(AppData.self, from: raw) {
            data = decoded
        }
        photo = UIImage(contentsOfFile: photoURL.path)
        #if DEBUG
        let args = ProcessInfo.processInfo.arguments
        if args.contains("-reset") { resetAll() }
        if args.contains("-seedDemo") && data.profile == nil { seedDemo() }
        #endif
    }

    private func commit(_ change: (inout AppData) -> Void) {
        change(&data)
        do {
            try JSONEncoder().encode(data).write(to: dataURL, options: .atomic)
        } catch {
            print("CaliCoach: failed to save data: \(error)")
        }
    }

    // MARK: Profile

    var profile: UserProfile? { data.profile }

    func completeOnboarding(_ profile: UserProfile) {
        commit { d in
            d.profile = profile
            d.measurements = [MeasurementEntry(date: .now, weightKg: profile.weightKg, heightCm: profile.heightCm)]
            d.logs.append(Self.assessmentLog(profile.assessment, date: .now))
        }
        rescheduleNotifications()
    }

    func updateProfile(_ change: (inout UserProfile) -> Void) {
        guard var p = data.profile else { return }
        let old = p
        change(&p)
        guard p != old else { return }
        commit { $0.profile = p }
        if p.reminders != old.reminders || p.schedule != old.schedule || p.level != old.level {
            rescheduleNotifications()
        }
    }

    func binding<T>(_ keyPath: WritableKeyPath<UserProfile, T>) -> Binding<T> {
        Binding(
            get: { (self.data.profile ?? UserProfile())[keyPath: keyPath] },
            set: { value in self.updateProfile { $0[keyPath: keyPath] = value } }
        )
    }

    func saveAssessment(_ assessment: Assessment) {
        updateProfile {
            $0.assessment = assessment
            $0.level = assessment.level
        }
        commit { $0.logs.append(Self.assessmentLog(assessment, date: .now)) }
    }

    static func assessmentLog(_ a: Assessment, date: Date) -> WorkoutLog {
        let pairs = [("pushup", a.pushups), ("pullup", a.pullups), ("dip", a.dips), ("squat", a.squats), ("plank", a.plankSeconds)]
        let sets = pairs.map { SetLog(exerciseId: $0.0, phase: .main, setNumber: 1, target: $0.1, value: $0.1, skipped: false) }
        return WorkoutLog(date: date, dayTitle: "Assessment", durationSeconds: 0, sets: sets, isAssessment: true)
    }

    func setPhoto(_ image: UIImage?) {
        if let image, let jpeg = image.squareThumbnail(512).jpegData(compressionQuality: 0.85) {
            try? jpeg.write(to: photoURL, options: .atomic)
            photo = UIImage(data: jpeg)
        } else {
            try? FileManager.default.removeItem(at: photoURL)
            photo = nil
        }
    }

    func resetAll() {
        commit { $0 = AppData() }
        setPhoto(nil)
        NotificationScheduler.clear()
    }

    // MARK: Plan & schedule

    var plan: [WorkoutDay] {
        guard let p = profile else { return [] }
        return PlanBuilder.build(level: p.level, daysPerWeek: p.schedule.daysPerWeek, progression: data.progression)
    }

    var orderedWorkoutWeekdays: [Int] {
        (profile?.schedule.weekdays ?? []).sorted { Weekday.order($0) < Weekday.order($1) }
    }

    func workout(on date: Date) -> WorkoutDay? {
        let weekday = Calendar.current.component(.weekday, from: date)
        let days = plan
        guard !days.isEmpty, let i = orderedWorkoutWeekdays.firstIndex(of: weekday) else { return nil }
        return days[i % days.count]
    }

    func nextWorkoutDate(after date: Date) -> Date? {
        for offset in 1...7 {
            if let d = Calendar.current.date(byAdding: .day, value: offset, to: date), workout(on: d) != nil { return d }
        }
        return nil
    }

    var workoutLogs: [WorkoutLog] { data.logs.filter { !$0.isAssessment } }

    func didWorkout(on date: Date) -> Bool {
        workoutLogs.contains { Calendar.current.isDate($0.date, inSameDayAs: date) }
    }

    /// Main exercises of the current plan, in plan order, without duplicates.
    var planExerciseIds: [String] {
        var seen = Set<String>()
        return plan.flatMap(\.main).map(\.exerciseId).filter { seen.insert($0).inserted }
    }

    var trackedExerciseIds: [String] {
        var seen = Set<String>()
        return data.logs.flatMap(\.sets)
            .filter { !$0.skipped && !(ExerciseLibrary.byId[$0.exerciseId]?.isMobility ?? true) }
            .map(\.exerciseId)
            .filter { seen.insert($0).inserted }
    }

    // MARK: Records

    func personalRecord(_ id: String) -> (value: Int, date: Date)? {
        var best: (value: Int, date: Date)?
        for log in data.logs {
            for set in log.sets where set.exerciseId == id && !set.skipped {
                if best == nil || set.value > best!.value { best = (set.value, log.date) }
            }
        }
        return best
    }

    func history(_ id: String) -> [ChartPoint] {
        data.logs.sorted { $0.date < $1.date }.compactMap { log in
            let values = log.sets.filter { $0.exerciseId == id && !$0.skipped }.map(\.value)
            guard let best = values.max() else { return nil }
            return ChartPoint(date: log.date, value: Double(best))
        }
    }

    func exerciseLevel(_ id: String) -> Level {
        ExerciseLibrary.get(id).level(for: personalRecord(id)?.value ?? 0)
    }

    @discardableResult
    func record(_ log: WorkoutLog) -> [PersonalRecord] {
        let done = log.sets.filter { !$0.skipped }
        guard !done.isEmpty else { return [] }

        var records: [PersonalRecord] = []
        var seen = Set<String>()
        for id in done.filter({ $0.phase == .main }).map(\.exerciseId) where seen.insert(id).inserted {
            let best = done.filter { $0.exerciseId == id }.map(\.value).max() ?? 0
            let previous = personalRecord(id)?.value
            if best > 0 && best > (previous ?? 0) {
                records.append(PersonalRecord(exerciseId: id, value: best, previous: previous))
            }
        }

        var progression = data.progression
        let mainSets = Dictionary(grouping: log.sets.filter { $0.phase == .main }, by: \.exerciseId)
        for (id, sets) in mainSets where sets.allSatisfy({ !$0.skipped && $0.value >= $0.target }) {
            progression[id, default: 0] += 1
        }

        commit { d in
            d.logs.append(log)
            d.progression = progression
        }
        return records
    }

    // MARK: Measurements

    var measurements: [MeasurementEntry] { data.measurements.sorted { $0.date < $1.date } }

    func addMeasurement(weightKg: Double, heightCm: Double) {
        commit { d in
            d.measurements.append(MeasurementEntry(date: .now, weightKg: weightKg, heightCm: heightCm))
            d.profile?.weightKg = weightKg
            d.profile?.heightCm = heightCm
        }
    }

    func deleteMeasurement(_ id: UUID) {
        commit { $0.measurements.removeAll { $0.id == id } }
    }

    var weighInDue: Bool {
        guard let p = profile, p.reminders.weighInEnabled else { return false }
        guard let last = data.measurements.map(\.date).max() else { return true }
        return Date().timeIntervalSince(last) > 6.5 * 86_400
    }

    // MARK: Notifications

    func rescheduleNotifications() {
        guard let p = profile else {
            NotificationScheduler.clear()
            return
        }
        let days = plan
        var titles: [Int: String] = [:]
        if !days.isEmpty {
            for (i, weekday) in orderedWorkoutWeekdays.enumerated() { titles[weekday] = days[i % days.count].title }
        }
        NotificationScheduler.reschedule(profile: p, dayTitles: titles)
    }

    // MARK: Demo data

    #if DEBUG
    private func seedDemo() {
        var p = UserProfile()
        p.name = "Alex"
        p.heightCm = 178
        p.weightKg = 76
        p.assessment = Assessment(pushups: 22, pullups: 6, dips: 10, squats: 35, plankSeconds: 60, skills: [.skinTheCat])
        p.level = p.assessment.level
        p.reminders.weighInEnabled = true
        p.createdAt = Calendar.current.date(byAdding: .day, value: -43, to: .now)!

        let cal = Calendar.current
        var logs = [Self.assessmentLog(p.assessment, date: p.createdAt)]
        let days = PlanBuilder.build(level: p.level, daysPerWeek: 3, progression: [:])
        for week in 0..<6 {
            for (j, offset) in [0, 2, 4].enumerated() {
                let date = cal.date(byAdding: .day, value: -42 + week * 7 + offset, to: .now)!
                let day = days[j]
                var sets: [SetLog] = []
                for item in day.main {
                    let step = item.exercise.progressionStep
                    for s in 1...item.sets {
                        let value = item.target + week * step + Int.random(in: -1...2) * step - (s - 1) * step / 2
                        sets.append(SetLog(exerciseId: item.exerciseId, phase: .main, setNumber: s, target: item.target, value: max(1, value), skipped: false))
                    }
                }
                logs.append(WorkoutLog(date: date, dayTitle: day.title, durationSeconds: 2_400 + Int.random(in: 0...600), sets: sets))
            }
        }
        let weights = [79.2, 78.6, 78.1, 77.5, 76.9, 76.0]
        let entries = weights.enumerated().map { i, w in
            MeasurementEntry(date: cal.date(byAdding: .day, value: -42 + i * 7, to: .now)!, weightKg: w, heightCm: 178)
        }
        commit { d in
            d.profile = p
            d.logs = logs
            d.measurements = entries
        }
    }
    #endif
}

extension UIImage {
    func squareThumbnail(_ side: CGFloat) -> UIImage {
        let scale = max(side / size.width, side / size.height)
        let w = size.width * scale, h = size.height * scale
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: CGSize(width: side, height: side), format: format).image { _ in
            draw(in: CGRect(x: (side - w) / 2, y: (side - h) / 2, width: w, height: h))
        }
    }
}
