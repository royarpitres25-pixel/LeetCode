import SwiftUI
import Combine

struct WorkoutSummary {
    let log: WorkoutLog
    let records: [PersonalRecord]
}

struct WorkoutView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss
    @StateObject private var session: WorkoutSession
    @State private var showEndDialog = false
    @State private var summary: WorkoutSummary?

    private let ticker = Timer.publish(every: 0.1, on: .main, in: .common).autoconnect()

    init(day: WorkoutDay, gender: Gender) {
        _session = StateObject(wrappedValue: WorkoutSession(day: day, gender: gender))
    }

    var body: some View {
        Group {
            if let summary {
                WorkoutSummaryView(summary: summary, gender: session.gender) { dismiss() }
            } else {
                VStack(spacing: 14) {
                    topBar
                    switch session.step {
                    case .exercise(let item, let set):
                        ExerciseStepView(session: session, item: item, set: set)
                    case .rest(let seconds, let phase, let label):
                        RestStepView(session: session, seconds: seconds, phase: phase, label: label)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 8)
            }
        }
        .onReceive(ticker) { _ in session.tick() }
        .onChange(of: session.isFinished) { _, finished in
            guard finished else { return }
            let log = session.makeLog()
            let records = store.record(log)
            withAnimation { summary = WorkoutSummary(log: log, records: records) }
        }
        .sheet(isPresented: Binding(
            get: { session.pendingValue != nil },
            set: { if !$0 { session.cancelConfirm() } }
        )) {
            if case .exercise(let item, _) = session.step, let value = session.pendingValue {
                ConfirmCountView(item: item, initial: value) { session.confirm($0) }
                    .presentationDetents([.medium])
            }
        }
        .confirmationDialog("End workout?", isPresented: $showEndDialog, titleVisibility: .visible) {
            Button("Finish & save progress") { session.finish() }
            Button("Discard workout", role: .destructive) { dismiss() }
            Button("Keep going", role: .cancel) {}
        }
        .onAppear { UIApplication.shared.isIdleTimerDisabled = true }
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
    }

    private var topBar: some View {
        HStack(spacing: 12) {
            Button { showEndDialog = true } label: {
                Image(systemName: "xmark")
                    .font(.headline)
                    .frame(width: 40, height: 40)
                    .background(Circle().fill(Theme.fill))
            }
            .accessibilityLabel("End workout")
            ProgressView(value: session.progress)
            TimelineView(.periodic(from: .now, by: 1)) { timeline in
                Text(clockString(Int(timeline.date.timeIntervalSince(session.startedAt))))
                    .font(.subheadline.bold().monospacedDigit())
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.top, 6)
    }
}

// MARK: - Exercise

private struct ExerciseStepView: View {
    @ObservedObject var session: WorkoutSession
    let item: PlannedExercise
    let set: Int

    var body: some View {
        let ex = item.exercise
        VStack(spacing: 14) {
            VStack(spacing: 4) {
                Text(item.phase.title)
                    .font(.system(.title, design: .rounded).weight(.heavy))
                Text(ex.name)
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(Theme.accent)
                Text(item.sets > 1 ? "Set \(set) of \(item.sets)" : " ")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)
            }

            VStack(spacing: 6) {
                MultiAngleFigure(kind: ex.animation, gender: session.gender, paused: session.isPaused) { date in
                    session.clock.elapsed(at: date)
                }
                .id(ex.id)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                Text(ex.cue)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 2)
                // Leaving the app for a demo pauses the set so the timer doesn't run out.
                DemoLink(exercise: ex) { if !session.isPaused { session.togglePause() } }
            }
            .padding(14)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(RoundedRectangle(cornerRadius: 28, style: .continuous).fill(Theme.card))
            .overlay(alignment: .topTrailing) {
                if session.isPaused {
                    Label("Paused", systemImage: "pause.fill")
                        .font(.caption.bold())
                        .padding(.horizontal, 10).padding(.vertical, 6)
                        .background(Capsule().fill(.ultraThinMaterial))
                        .padding(12)
                }
            }

            metric(ex)
                .frame(height: 104)

            HStack(spacing: 18) {
                ControlButton(title: "Skip", systemImage: "forward.end.fill") { session.skip() }
                ControlButton(title: session.isPaused ? "Resume" : "Pause",
                              systemImage: session.isPaused ? "play.fill" : "pause.fill") { session.togglePause() }
                ControlButton(title: "Done", systemImage: "checkmark", prominent: true) { session.done() }
            }
        }
    }

    @ViewBuilder private func metric(_ ex: Exercise) -> some View {
        if ex.type == .time {
            TimelineView(.periodic(from: .now, by: 0.1)) { timeline in
                let remaining = Double(item.target) - session.clock.elapsed(at: timeline.date)
                VStack(spacing: 2) {
                    if remaining > 0 {
                        Text(clockString(Int(ceil(remaining))))
                            .font(.system(size: 68, weight: .bold, design: .rounded))
                            .monospacedDigit()
                        Text("\(ex.isMobility ? "time" : "hold") · target \(Exercise.format(seconds: item.target))")
                            .font(.subheadline).foregroundStyle(.secondary)
                    } else {
                        Text("+" + clockString(Int(-remaining)))
                            .font(.system(size: 68, weight: .bold, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(.green)
                        Text(ex.isMobility ? "Time's up! Tap Done" : "Target reached! Keep holding or tap Done")
                            .font(.subheadline).foregroundStyle(.secondary)
                    }
                }
            }
        } else {
            VStack(spacing: 2) {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text("\(session.reps)")
                        .font(.system(size: 68, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .contentTransition(.numericText())
                        .animation(.snappy, value: session.reps)
                    Text("/ \(item.target)")
                        .font(.title2.bold())
                        .foregroundStyle(.secondary)
                }
                Text("reps · follow the coach's pace")
                    .font(.subheadline).foregroundStyle(.secondary)
            }
        }
    }
}

// MARK: - Break

private struct RestStepView: View {
    @ObservedObject var session: WorkoutSession
    let seconds: Int
    let phase: WorkoutPhase
    let label: String

    var body: some View {
        VStack(spacing: 18) {
            VStack(spacing: 4) {
                Text(phase.title)
                    .font(.system(.title, design: .rounded).weight(.heavy))
                Text(label)
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(Theme.accent)
            }

            Spacer(minLength: 0)

            TimelineView(.periodic(from: .now, by: 0.05)) { timeline in
                let total = Double(seconds + session.extraRest)
                let remaining = max(0, total - session.clock.elapsed(at: timeline.date))
                ZStack {
                    Circle().stroke(Theme.accent.opacity(0.15), lineWidth: 20)
                    Circle()
                        .trim(from: 0, to: total > 0 ? remaining / total : 0)
                        .stroke(Theme.accent, style: StrokeStyle(lineWidth: 20, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    VStack(spacing: 0) {
                        Text(clockString(Int(ceil(remaining))))
                            .font(.system(size: 84, weight: .bold, design: .rounded))
                            .monospacedDigit()
                        Text(session.isPaused ? "Paused" : (label == "Break" ? "rest" : "starting soon"))
                            .font(.headline)
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(width: 270, height: 270)
            }

            Spacer(minLength: 0)

            if let next = session.upcoming {
                HStack(spacing: 12) {
                    ExerciseThumbnail(kind: next.item.exercise.animation, gender: session.gender, size: 60)
                    VStack(alignment: .leading, spacing: 3) {
                        Text("NEXT UP").font(.caption.bold()).foregroundStyle(.secondary)
                        Text(next.item.exercise.name).font(.headline)
                        Text(next.item.sets > 1 ? "Set \(next.set) of \(next.item.sets) · \(next.item.exercise.format(next.item.target))"
                                                : next.item.exercise.format(next.item.target))
                            .font(.caption).foregroundStyle(.secondary)
                    }
                    Spacer()
                }
                .cardStyle(padding: 12)
            }

            HStack(spacing: 18) {
                ControlButton(title: "Skip", systemImage: "forward.end.fill") { session.skip() }
                ControlButton(title: session.isPaused ? "Resume" : "Pause",
                              systemImage: session.isPaused ? "play.fill" : "pause.fill") { session.togglePause() }
                ControlButton(title: "+10 sec", systemImage: "plus", prominent: true) { session.addTenSeconds() }
            }
        }
    }
}

private struct ControlButton: View {
    let title: String
    let systemImage: String
    var prominent = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: systemImage)
                    .font(.title2.weight(.bold))
                    .frame(width: 68, height: 68)
                    .foregroundStyle(prominent ? Color.white : Color.primary)
                    .background(Circle().fill(prominent ? Theme.accent : Theme.fill))
                Text(title).font(.caption.weight(.semibold)).foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.impact(weight: .light), trigger: title)
    }
}

// MARK: - Confirm reps / seconds

private struct ConfirmCountView: View {
    let item: PlannedExercise
    let onSave: (Int) -> Void
    @State private var value: Int

    init(item: PlannedExercise, initial: Int, onSave: @escaping (Int) -> Void) {
        self.item = item
        self.onSave = onSave
        _value = State(initialValue: initial)
    }

    var body: some View {
        let ex = item.exercise
        VStack(spacing: 18) {
            VStack(spacing: 4) {
                Text(ex.type == .reps ? "How many reps did you do?" : "How long did you hold?")
                    .font(.title3.bold())
                Text(ex.name).foregroundStyle(.secondary)
            }
            .padding(.top, 24)

            HStack(spacing: 24) {
                stepButton("minus") { value = max(0, value - 1) }
                Text(ex.type == .reps ? "\(value)" : Exercise.format(seconds: value))
                    .font(.system(size: 64, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .contentTransition(.numericText())
                    .frame(minWidth: 130)
                stepButton("plus") { value += 1 }
            }

            Text("Target: \(ex.format(item.target))")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(value >= item.target ? Color.green : Color.secondary)

            Spacer(minLength: 0)

            Button("Save") { onSave(value) }
                .buttonStyle(PrimaryButtonStyle())
        }
        .padding(20)
        .animation(.snappy, value: value)
    }

    private func stepButton(_ icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.title2.bold())
                .frame(width: 58, height: 58)
                .background(Circle().fill(Theme.fill))
        }
        .buttonStyle(.plain)
        .buttonRepeatBehavior(.enabled)
    }
}

// MARK: - Summary

private struct WorkoutSummaryView: View {
    let summary: WorkoutSummary
    let gender: Gender
    let onDone: () -> Void

    var body: some View {
        let mainSets = summary.log.sets.filter { $0.phase == .main && !$0.skipped }
        let reps = mainSets.filter { ExerciseLibrary.get($0.exerciseId).type == .reps }.reduce(0) { $0 + $1.value }
        let hold = mainSets.filter { ExerciseLibrary.get($0.exerciseId).type == .time }.reduce(0) { $0 + $1.value }
        var order: [String] = []
        for set in mainSets where !order.contains(set.exerciseId) { order.append(set.exerciseId) }

        return VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 18) {
                    Image(systemName: "trophy.fill")
                        .font(.system(size: 56))
                        .foregroundStyle(.yellow)
                        .padding(.top, 30)
                    VStack(spacing: 4) {
                        Text("Workout complete!").font(.largeTitle.bold())
                        Text(summary.log.dayTitle).font(.headline).foregroundStyle(.secondary)
                    }
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                        StatTile(title: "Duration", value: clockString(summary.log.durationSeconds), systemImage: "clock.fill")
                        StatTile(title: "Sets done", value: "\(mainSets.count)", systemImage: "square.stack.3d.up.fill")
                        StatTile(title: "Total reps", value: "\(reps)", systemImage: "repeat")
                        StatTile(title: "Hold time", value: Exercise.format(seconds: hold), systemImage: "timer")
                    }

                    if !summary.records.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            Label("New personal records", systemImage: "star.fill")
                                .font(.headline)
                                .foregroundStyle(.yellow)
                            ForEach(summary.records) { pr in
                                let ex = ExerciseLibrary.get(pr.exerciseId)
                                HStack {
                                    Text(ex.name).font(.subheadline.weight(.semibold))
                                    Spacer()
                                    if let previous = pr.previous {
                                        Text(ex.format(previous)).font(.caption).foregroundStyle(.secondary).strikethrough()
                                    }
                                    Text(ex.format(pr.value)).font(.subheadline.bold()).foregroundStyle(.green)
                                }
                            }
                        }
                        .cardStyle()
                    }

                    if !order.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("What you did").font(.headline)
                            ForEach(order, id: \.self) { id in
                                let ex = ExerciseLibrary.get(id)
                                let values = mainSets.filter { $0.exerciseId == id }.map { ex.type == .reps ? "\($0.value)" : Exercise.format(seconds: $0.value) }
                                HStack {
                                    ExerciseThumbnail(kind: ex.animation, gender: gender, size: 40)
                                    Text(ex.name).font(.subheadline.weight(.semibold))
                                    Spacer()
                                    Text(values.joined(separator: " · ")).font(.subheadline.monospacedDigit()).foregroundStyle(.secondary)
                                }
                            }
                        }
                        .cardStyle()
                    }
                }
                .padding(20)
            }
            Button("Done", action: onDone)
                .buttonStyle(PrimaryButtonStyle())
                .padding(20)
        }
    }
}
