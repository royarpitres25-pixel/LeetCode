import SwiftUI
import Charts

struct ReportView: View {
    @EnvironmentObject private var store: AppStore

    var body: some View {
        let level = store.profile?.level ?? .beginner
        let planIds = store.planExerciseIds
        let others = store.trackedExerciseIds.filter { !planIds.contains($0) }

        List {
            Section {
                OverallLevelCard(level: level, exerciseIds: planIds)
            }
            .listRowInsets(EdgeInsets())
            .listRowBackground(Color.clear)

            Section {
                ForEach(planIds, id: \.self) { id in
                    NavigationLink { ExerciseDetailView(exerciseId: id) } label: { ExerciseReportRow(exerciseId: id) }
                }
            } header: {
                Text("\(level.label) plan exercises")
            } footer: {
                Text("Each exercise has its own level based on your personal record.")
            }

            if !others.isEmpty {
                Section("Other tracked exercises") {
                    ForEach(others, id: \.self) { id in
                        NavigationLink { ExerciseDetailView(exerciseId: id) } label: { ExerciseReportRow(exerciseId: id) }
                    }
                }
            }
        }
        .navigationTitle("Report")
    }
}

private struct OverallLevelCard: View {
    @EnvironmentObject private var store: AppStore
    let level: Level
    let exerciseIds: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Overall level").font(.subheadline).foregroundStyle(.secondary)
                    Text(level.label).font(.system(size: 36, weight: .heavy, design: .rounded)).foregroundStyle(level.color)
                }
                Spacer()
                Image(systemName: "medal.fill").font(.system(size: 40)).foregroundStyle(level.color.gradient)
            }

            if let next = level.next {
                let ready = exerciseIds.filter { store.exerciseLevel($0) >= next }.count
                let total = max(1, exerciseIds.count)
                VStack(alignment: .leading, spacing: 6) {
                    ProgressView(value: Double(ready), total: Double(total)).tint(next.color)
                    Text("\(ready) of \(exerciseIds.count) exercises at \(next.label) level")
                        .font(.caption).foregroundStyle(.secondary)
                }
                if !exerciseIds.isEmpty && Double(ready) / Double(total) >= 0.7 {
                    Button {
                        store.updateProfile { $0.level = next }
                    } label: {
                        Label("Move up to \(next.label)", systemImage: "arrow.up.circle.fill")
                    }
                    .buttonStyle(.borderedProminent)
                }
            } else {
                Text("Top level reached. Keep chasing PRs and new skills.")
                    .font(.caption).foregroundStyle(.secondary)
            }

            HStack(spacing: 10) {
                StatTile(title: "Workouts", value: "\(store.workoutLogs.count)", systemImage: "flame.fill")
                StatTile(title: "Sets logged", value: "\(store.workoutLogs.flatMap(\.sets).filter { !$0.skipped && $0.phase == .main }.count)", systemImage: "square.stack.3d.up.fill")
            }
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(Color(.systemBackground)))
    }
}

private struct ExerciseReportRow: View {
    @EnvironmentObject private var store: AppStore
    let exerciseId: String

    var body: some View {
        let ex = ExerciseLibrary.get(exerciseId)
        let pr = store.personalRecord(exerciseId)
        HStack(spacing: 12) {
            ExerciseThumbnail(kind: ex.animation, gender: store.profile?.gender ?? .male, size: 46)
            VStack(alignment: .leading, spacing: 3) {
                Text(ex.name).font(.subheadline.weight(.semibold))
                Text(pr.map { "PR \(ex.format($0.value))" } ?? "No data yet")
                    .font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            LevelBadge(level: store.exerciseLevel(exerciseId))
        }
    }
}

struct ExerciseDetailView: View {
    @EnvironmentObject private var store: AppStore
    let exerciseId: String
    @State private var selection: Date?

    var body: some View {
        let ex = ExerciseLibrary.get(exerciseId)
        let points = store.history(exerciseId)
        let pr = store.personalRecord(exerciseId)
        let level = store.exerciseLevel(exerciseId)

        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                MultiAngleFigure(kind: ex.animation, gender: store.profile?.gender ?? .male, insetSize: 88)
                    .padding(10)
                    .frame(height: 260)
                    .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Theme.card))

                HStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(ex.name).font(.title2.bold())
                        LevelBadge(level: level)
                        Text("Intermediate at \(ex.format(ex.intermediateAt))\nAdvanced at \(ex.format(ex.advancedAt))")
                            .font(.caption).foregroundStyle(.secondary)
                        DemoLink(exercise: ex)
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Progress").font(.headline)
                    Text("Touch and drag on the graph to see each value.").font(.caption).foregroundStyle(.secondary)
                    if points.isEmpty {
                        Text("No data yet. Finish a workout with this exercise to start your graph.")
                            .font(.subheadline).foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity, minHeight: 160)
                    } else {
                        TrendChart(points: points, selection: $selection, label: ex.unit) { ex.format(Int($0)) }
                            .frame(height: 240)
                            .padding(.top, 8)
                    }
                }
                .cardStyle()

                HStack(spacing: 14) {
                    Image(systemName: "trophy.fill").font(.system(size: 34)).foregroundStyle(.yellow)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Personal record").font(.subheadline).foregroundStyle(.secondary)
                        Text(pr.map { ex.format($0.value) } ?? "–").font(.title.bold())
                        if let pr {
                            Text(pr.date.formatted(date: .long, time: .omitted)).font(.caption).foregroundStyle(.secondary)
                        }
                    }
                    Spacer()
                }
                .cardStyle()

                if !points.isEmpty {
                    VStack(alignment: .leading, spacing: 0) {
                        Text("Sessions").font(.headline).padding(.bottom, 6)
                        ForEach(points.reversed()) { point in
                            HStack {
                                Text(point.date.formatted(date: .abbreviated, time: .omitted))
                                Spacer()
                                Text(ex.format(Int(point.value))).monospacedDigit().foregroundStyle(.secondary)
                                if Int(point.value) == pr?.value {
                                    Image(systemName: "star.fill").font(.caption).foregroundStyle(.yellow)
                                }
                            }
                            .font(.subheadline)
                            .padding(.vertical, 8)
                            Divider()
                        }
                    }
                    .cardStyle()
                }
            }
            .padding(16)
        }
        .navigationTitle(ex.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// Line chart with a touch-to-inspect callout.
struct TrendChart: View {
    let points: [ChartPoint]
    @Binding var selection: Date?
    let label: String
    let format: (Double) -> String
    @State private var touching: Date?

    private var selected: ChartPoint? {
        guard let selection else { return nil }
        return points.min { abs($0.date.timeIntervalSince(selection)) < abs($1.date.timeIntervalSince(selection)) }
    }

    var body: some View {
        let values = points.map(\.value)
        let low = values.min() ?? 0
        let high = values.max() ?? 1
        let pad = max(1, (high - low) * 0.25)

        Chart {
            ForEach(points) { p in
                AreaMark(x: .value("Date", p.date), yStart: .value(label, low - pad), yEnd: .value(label, p.value))
                    .interpolationMethod(.monotone)
                    .foregroundStyle(LinearGradient(colors: [Theme.accent.opacity(0.25), Theme.accent.opacity(0.02)], startPoint: .top, endPoint: .bottom))
                LineMark(x: .value("Date", p.date), y: .value(label, p.value))
                    .interpolationMethod(.monotone)
                    .foregroundStyle(Theme.accent)
                    .lineStyle(StrokeStyle(lineWidth: 3, lineCap: .round))
                PointMark(x: .value("Date", p.date), y: .value(label, p.value))
                    .foregroundStyle(Theme.accent)
                    .symbolSize(p.date == selected?.date ? 160 : 36)
            }
            if let s = selected {
                RuleMark(x: .value("Date", s.date))
                    .foregroundStyle(Color.secondary.opacity(0.5))
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 3]))
                    .annotation(position: .top, spacing: 4, overflowResolution: .init(x: .fit(to: .chart), y: .fit(to: .chart))) {
                        VStack(spacing: 2) {
                            Text(format(s.value)).font(.headline)
                            Text(s.date.formatted(date: .abbreviated, time: .omitted)).font(.caption2).foregroundStyle(.secondary)
                        }
                        .padding(.horizontal, 10).padding(.vertical, 6)
                        .background(RoundedRectangle(cornerRadius: 10).fill(Color(.systemBackground)).shadow(color: .black.opacity(0.15), radius: 4, y: 2))
                    }
            }
        }
        .chartYScale(domain: (low - pad)...(high + pad))
        // Native touch selection; the last touched value stays visible after the finger lifts.
        .chartXSelection(value: $touching)
        .onChange(of: touching) { _, date in
            if let date { selection = date }
        }
        .sensoryFeedback(.selection, trigger: selected?.date)
    }
}
