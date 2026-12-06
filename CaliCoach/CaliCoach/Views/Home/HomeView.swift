import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var store: AppStore

    private enum Route: Hashable {
        case report, measurements, settings, profile
    }

    @State private var path: [Route] = []
    @State private var selectedDate = Calendar.current.startOfDay(for: .now)
    @State private var activeWorkout: WorkoutDay?

    private var gender: Gender { store.profile?.gender ?? .male }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    greeting
                    WeekStrip(selected: $selectedDate)
                    if store.weighInDue { weighInBanner }
                    dayContent
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 24)
            }
            .safeAreaInset(edge: .bottom) { startBar }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Menu {
                        Button { path.append(.report) } label: { Label("Report", systemImage: "chart.xyaxis.line") }
                        Button { path.append(.measurements) } label: { Label("Measurements", systemImage: "ruler") }
                        Button { path.append(.settings) } label: { Label("Settings", systemImage: "gearshape") }
                    } label: {
                        Image(systemName: "line.3.horizontal")
                    }
                    .accessibilityLabel("More options")
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { path.append(.profile) } label: {
                        AvatarView(image: store.photo, name: store.profile?.name ?? "", size: 34)
                    }
                }
            }
            .navigationDestination(for: Route.self) { route in
                switch route {
                case .report: ReportView()
                case .measurements: MeasurementsView()
                case .settings: SettingsView()
                case .profile: ProfileView()
                }
            }
        }
        .fullScreenCover(item: $activeWorkout) { day in
            WorkoutView(day: day, gender: gender)
                .environmentObject(store)
        }
    }

    private var greeting: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(Date.now.formatted(.dateTime.weekday(.wide).day().month(.wide)))
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)
                .textCase(.uppercase)
            Text("Hi, \(store.profile?.name ?? "there")")
                .font(.largeTitle.bold())
        }
    }

    private var weighInBanner: some View {
        Button { path.append(.measurements) } label: {
            HStack(spacing: 12) {
                Image(systemName: "scalemass.fill").font(.title2).foregroundStyle(.blue)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Weekly weigh-in").font(.headline)
                    Text("It's been a week. Log your weight to keep your trend accurate.")
                        .font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: "chevron.right").foregroundStyle(.tertiary)
            }
            .cardStyle(padding: 14)
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder private var dayContent: some View {
        if let day = store.workout(on: selectedDate) {
            DayHeaderCard(day: day, date: selectedDate, level: store.profile?.level ?? .beginner, done: store.didWorkout(on: selectedDate))
            ExerciseSection(title: "Warm Up", systemImage: "flame.fill", items: day.warmup, gender: gender)
            ExerciseSection(title: "Main Workout", systemImage: "dumbbell.fill", items: day.main, gender: gender)
            ExerciseSection(title: "Cool Down", systemImage: "leaf.fill", items: day.cooldown, gender: gender)
        } else {
            restDayCard
        }
    }

    private var restDayCard: some View {
        VStack(spacing: 10) {
            FigureLoop(kind: .standing, gender: gender).frame(height: 150)
            Text("Rest day").font(.title2.bold())
            Text("Recovery is where you get stronger. Stretch, walk, sleep well.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
            if let next = store.nextWorkoutDate(after: selectedDate), let day = store.workout(on: next) {
                Text("Next: \(next.formatted(.dateTime.weekday(.wide))) · \(day.title)")
                    .font(.subheadline.weight(.semibold))
                    .padding(.top, 4)
            }
        }
        .frame(maxWidth: .infinity)
        .cardStyle(padding: 20)
    }

    @ViewBuilder private var startBar: some View {
        let today = Calendar.current.isDateInToday(selectedDate)
        if let day = store.workout(on: selectedDate) {
            let done = store.didWorkout(on: selectedDate)
            Button { activeWorkout = day } label: {
                Label(done ? "Train Again" : (today ? "Start Workout" : "Start This Workout"), systemImage: "play.fill")
            }
            .buttonStyle(PrimaryButtonStyle())
            .padding(.horizontal, 16)
            .padding(.bottom, 8)
        } else if let next = store.nextWorkoutDate(after: selectedDate), let day = store.workout(on: next) {
            Button { activeWorkout = day } label: {
                Label("Train anyway: \(day.title)", systemImage: "bolt.fill")
            }
            .buttonStyle(PrimaryButtonStyle())
            .padding(.horizontal, 16)
            .padding(.bottom, 8)
        }
    }
}

private struct WeekStrip: View {
    @EnvironmentObject private var store: AppStore
    @Binding var selected: Date

    private var days: [Date] {
        var cal = Calendar.current
        cal.firstWeekday = 2
        let start = cal.dateInterval(of: .weekOfYear, for: .now)?.start ?? .now
        return (0..<7).compactMap { cal.date(byAdding: .day, value: $0, to: start) }
    }

    var body: some View {
        HStack(spacing: 6) {
            ForEach(days, id: \.self) { day in
                let isSelected = Calendar.current.isDate(day, inSameDayAs: selected)
                let isToday = Calendar.current.isDateInToday(day)
                let hasWorkout = store.workout(on: day) != nil
                let done = store.didWorkout(on: day)
                Button { selected = day } label: {
                    VStack(spacing: 6) {
                        Text(day.formatted(.dateTime.weekday(.narrow)))
                            .font(.caption.bold())
                            .foregroundStyle(isSelected ? Color.white.opacity(0.85) : Color.secondary)
                        Text(day.formatted(.dateTime.day())).font(.headline)
                        ZStack {
                            if done {
                                Image(systemName: "checkmark.circle.fill").font(.caption2)
                            } else if hasWorkout {
                                Circle().frame(width: 6, height: 6)
                            }
                        }
                        .frame(height: 12)
                        .foregroundStyle(isSelected ? Color.white : (done ? Color.green : Theme.accent))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .foregroundStyle(isSelected ? Color.white : Color.primary)
                    .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(isSelected ? Theme.accent : Theme.card))
                    .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Theme.accent, lineWidth: isToday && !isSelected ? 1.5 : 0))
                }
                .buttonStyle(.plain)
            }
        }
        .sensoryFeedback(.selection, trigger: selected)
    }
}

private struct DayHeaderCard: View {
    let day: WorkoutDay
    let date: Date
    let level: Level
    let done: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(Calendar.current.isDateInToday(date) ? "TODAY'S WORKOUT" : date.formatted(.dateTime.weekday(.wide)).uppercased())
                    .font(.caption.bold())
                    .foregroundStyle(Theme.accent)
                Spacer()
                if done {
                    Label("Completed", systemImage: "checkmark.seal.fill")
                        .font(.caption.bold())
                        .foregroundStyle(.green)
                }
            }
            Text(day.title).font(.title.bold())
            HStack(spacing: 8) {
                LevelBadge(level: level)
                chip("clock", "~\(day.estimatedMinutes) min")
                chip("list.bullet", "\(day.main.count) exercises")
                chip("square.stack.3d.up", "\(day.totalSets) sets")
            }
        }
        .cardStyle()
    }

    private func chip(_ icon: String, _ text: String) -> some View {
        Label(text, systemImage: icon)
            .font(.caption.weight(.medium))
            .foregroundStyle(.secondary)
            .lineLimit(1)
            .fixedSize()
    }
}

private struct ExerciseSection: View {
    let title: String
    let systemImage: String
    let items: [PlannedExercise]
    let gender: Gender

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(title, systemImage: systemImage)
                .font(.headline)
                .foregroundStyle(Theme.accent)
            VStack(spacing: 0) {
                ForEach(Array(items.enumerated()), id: \.element.id) { i, item in
                    HStack(spacing: 12) {
                        ExerciseThumbnail(kind: item.exercise.animation, gender: gender)
                        VStack(alignment: .leading, spacing: 3) {
                            Text(item.exercise.name).font(.subheadline.weight(.semibold))
                            Text(item.detail).font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Link(destination: item.exercise.demoURL) {
                            Image(systemName: "play.rectangle.fill")
                                .font(.title3)
                                .foregroundStyle(.red)
                                .frame(width: 36, height: 36)
                        }
                        .accessibilityLabel("Watch \(item.exercise.name) demo on YouTube")
                    }
                    .padding(.vertical, 8)
                    if i < items.count - 1 { Divider().padding(.leading, 68) }
                }
            }
            .cardStyle(padding: 12)
        }
    }
}
