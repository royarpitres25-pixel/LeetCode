import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject private var store: AppStore

    private enum Step: Int, CaseIterable {
        case welcome, basics, body, strength, skills, result, frequency, days, reminders, weighIn
    }

    @State private var step: Step = .welcome
    @State private var draft = UserProfile()
    @State private var forward = true

    var body: some View {
        VStack(spacing: 0) {
            if step != .welcome {
                HStack(spacing: 12) {
                    Button { go(-1) } label: {
                        Image(systemName: "chevron.left")
                            .font(.headline)
                            .frame(width: 40, height: 40)
                            .background(Circle().fill(Theme.fill))
                    }
                    .accessibilityLabel("Back")
                    ProgressView(value: Double(step.rawValue), total: Double(Step.allCases.count - 1))
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
            }

            ScrollView {
                content
                    .padding(20)
                    .id(step)
                    .transition(.asymmetric(
                        insertion: .move(edge: forward ? .trailing : .leading).combined(with: .opacity),
                        removal: .opacity
                    ))
            }
            .scrollDismissesKeyboard(.interactively)

            Button(buttonTitle) { go(1) }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(!canContinue)
                .padding(.horizontal, 20)
                .padding(.bottom, 12)
        }
        .onChange(of: draft.reminders.workoutEnabled) { _, on in
            if on { Task { await NotificationScheduler.requestAuthorization() } }
        }
        .onChange(of: draft.reminders.weighInEnabled) { _, on in
            if on { Task { await NotificationScheduler.requestAuthorization() } }
        }
    }

    private var buttonTitle: String {
        switch step {
        case .welcome: "Get Started"
        case .weighIn: "Build My Plan"
        default: "Continue"
        }
    }

    private var canContinue: Bool {
        switch step {
        case .basics: !draft.name.trimmingCharacters(in: .whitespaces).isEmpty
        case .days: draft.schedule.weekdays.count == draft.schedule.daysPerWeek
        default: true
        }
    }

    private func go(_ delta: Int) {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        if delta > 0 && step == .weighIn {
            finish()
            return
        }
        if delta > 0 && step == .skills { draft.level = draft.assessment.level }
        guard let next = Step(rawValue: step.rawValue + delta) else { return }
        forward = delta > 0
        withAnimation(.snappy) { step = next }
    }

    private func finish() {
        var profile = draft
        profile.name = profile.name.trimmingCharacters(in: .whitespaces)
        profile.createdAt = .now
        withAnimation { store.completeOnboarding(profile) }
    }

    @ViewBuilder private var content: some View {
        switch step {
        case .welcome: welcome
        case .basics: basics
        case .body: bodyStep
        case .strength: strength
        case .skills: skills
        case .result: result
        case .frequency: frequency
        case .days: days
        case .reminders: reminders
        case .weighIn: weighIn
        }
    }

    // MARK: Steps

    private var welcome: some View {
        VStack(spacing: 22) {
            FigureLoop(kind: .pushup, gender: .male)
                .frame(height: 200)
                .padding(.top, 30)
            VStack(spacing: 8) {
                Text("CaliCoach").font(.system(size: 42, weight: .heavy, design: .rounded))
                Text("Learn calisthenics skills with a plan built around your level and your week.")
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
            }
            VStack(alignment: .leading, spacing: 14) {
                Label("A quick strength check to find your level", systemImage: "gauge.with.dots.needle.33percent")
                Label("Guided workouts with an animated coach", systemImage: "figure.strengthtraining.functional")
                Label("Graphs and personal records for every exercise", systemImage: "chart.line.uptrend.xyaxis")
            }
            .font(.callout.weight(.medium))
            .cardStyle()
        }
        .frame(maxWidth: .infinity)
    }

    private var basics: some View {
        VStack(alignment: .leading, spacing: 18) {
            StepHeader(title: "About you", subtitle: "Your coach will look like you in every exercise animation.")
            TextField("Your name", text: $draft.name)
                .textContentType(.givenName)
                .autocorrectionDisabled()
                .submitLabel(.done)
                .font(.title3)
                .padding(16)
                .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Theme.card))
            HStack(spacing: 12) {
                ForEach(Gender.allCases) { gender in
                    let on = draft.gender == gender
                    Button { draft.gender = gender } label: {
                        VStack(spacing: 8) {
                            FigureLoop(kind: .standing, gender: gender).frame(height: 150)
                            Text(gender.label).font(.headline)
                        }
                        .padding(12)
                        .frame(maxWidth: .infinity)
                        .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(on ? Theme.accent.opacity(0.14) : Theme.card))
                        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(on ? Theme.accent : Color.clear, lineWidth: 2))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var bodyStep: some View {
        VStack(alignment: .leading, spacing: 14) {
            StepHeader(title: "Your body", subtitle: "We use height and weight to work out your BMI.")
            MeasureSlider(title: "Height", value: $draft.heightCm, range: 120...220, step: 1, format: "%.0f cm")
            MeasureSlider(title: "Weight", value: $draft.weightKg, range: 30...200, step: 0.5, format: "%.1f kg")
            BMICard(heightCm: draft.heightCm, weightKg: draft.weightKg)
        }
    }

    private var strength: some View {
        VStack(alignment: .leading, spacing: 14) {
            StepHeader(title: "What can you do right now?", subtitle: "Your max in one set with good form. A best guess is fine.")
            AssessmentFields(assessment: $draft.assessment)
        }
    }

    private var skills: some View {
        VStack(alignment: .leading, spacing: 14) {
            StepHeader(title: "Any skills already?", subtitle: "Select every skill you can perform or hold with control. Skip if none yet.")
            SkillGrid(selection: $draft.assessment.skills)
        }
    }

    private var result: some View {
        VStack(spacing: 18) {
            Text("Your level").font(.headline).foregroundStyle(.secondary).padding(.top, 10)
            ZStack {
                Circle().stroke(draft.level.color.opacity(0.15), lineWidth: 16)
                Circle()
                    .trim(from: 0, to: Double(draft.assessment.score) / Double(Assessment.maxScore))
                    .stroke(draft.level.color, style: StrokeStyle(lineWidth: 16, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                VStack(spacing: 2) {
                    Text(draft.level.label).font(.title.bold()).foregroundStyle(draft.level.color)
                    Text("score \(draft.assessment.score) / \(Assessment.maxScore)").font(.subheadline).foregroundStyle(.secondary)
                }
            }
            .frame(width: 220, height: 220)
            Text(draft.level.summary)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
            VStack(alignment: .leading, spacing: 10) {
                Text("Feels off? Pick your level").font(.subheadline.weight(.semibold))
                Picker("Level", selection: $draft.level) {
                    ForEach(Level.allCases) { Text($0.label).tag($0) }
                }
                .pickerStyle(.segmented)
            }
            .cardStyle()
        }
        .frame(maxWidth: .infinity)
        .animation(.snappy, value: draft.level)
    }

    private var frequency: some View {
        VStack(alignment: .leading, spacing: 14) {
            StepHeader(title: "How often can you train?", subtitle: "Pick what fits your week. You can change it later in Settings.")
            frequencyOption(3, title: "3 days a week", detail: "Balanced and easy to fit in.", split: "Push & Core · Pull & Legs · Full Body & Skills")
            frequencyOption(5, title: "5 days a week", detail: "Faster progress, more volume.", split: "Push · Pull · Legs & Core · Skills · Full Body")
        }
    }

    private func frequencyOption(_ days: Int, title: String, detail: String, split: String) -> some View {
        let on = draft.schedule.daysPerWeek == days
        return Button {
            draft.schedule = WorkoutSchedule.defaults(for: days)
        } label: {
            HStack(spacing: 14) {
                Text("\(days)")
                    .font(.system(size: 34, weight: .heavy, design: .rounded))
                    .foregroundStyle(on ? Color.white : Theme.accent)
                    .frame(width: 64, height: 64)
                    .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(on ? Theme.accent : Theme.accent.opacity(0.12)))
                VStack(alignment: .leading, spacing: 4) {
                    Text(title).font(.headline)
                    Text(detail).font(.subheadline).foregroundStyle(.secondary)
                    Text(split).font(.caption).foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
            }
            .padding(14)
            .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Theme.card))
            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(on ? Theme.accent : Color.clear, lineWidth: 2))
        }
        .buttonStyle(.plain)
    }

    private var days: some View {
        let count = draft.schedule.daysPerWeek
        let plan = PlanBuilder.build(level: draft.level, daysPerWeek: count, progression: [:])
        let ordered = draft.schedule.weekdays.sorted { Weekday.order($0) < Weekday.order($1) }
        return VStack(alignment: .leading, spacing: 16) {
            StepHeader(title: "Pick your training days", subtitle: "Choose \(count) days. Rest days are part of the plan.")
            WeekdayPicker(selection: $draft.schedule.weekdays, limit: count)
            Text("\(draft.schedule.weekdays.count) of \(count) selected")
                .font(.caption)
                .foregroundStyle(draft.schedule.weekdays.count == count ? Color.secondary : Color.orange)
            VStack(spacing: 0) {
                ForEach(Array(ordered.enumerated()), id: \.element) { i, weekday in
                    HStack {
                        Text(Weekday.name(weekday)).font(.subheadline.weight(.semibold))
                        Spacer()
                        Text(plan[i % plan.count].title).font(.subheadline).foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 10)
                    if i < ordered.count - 1 { Divider() }
                }
            }
            .cardStyle()
        }
    }

    private var reminders: some View {
        VStack(alignment: .leading, spacing: 14) {
            StepHeader(title: "Want reminders?", subtitle: "We'll nudge you on your training days.")
            VStack(spacing: 14) {
                Toggle("Remind me to work out", isOn: $draft.reminders.workoutEnabled).font(.headline)
                if draft.reminders.workoutEnabled {
                    Divider()
                    TimeOfDayPicker(title: "Reminder time", hour: $draft.reminders.workoutHour, minute: $draft.reminders.workoutMinute)
                }
            }
            .cardStyle()
            Label("Alarm-style reminders are coming soon.", systemImage: "alarm")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .animation(.snappy, value: draft.reminders.workoutEnabled)
    }

    private var weighIn: some View {
        VStack(alignment: .leading, spacing: 14) {
            StepHeader(title: "Weekly weigh-in", subtitle: "Logging your weight once a week shows the bigger picture without the daily noise.")
            VStack(spacing: 14) {
                Toggle("Weekly weight check reminder", isOn: $draft.reminders.weighInEnabled).font(.headline)
                if draft.reminders.weighInEnabled {
                    Divider()
                    LabeledContent("Day") {
                        Picker("Day", selection: $draft.reminders.weighInWeekday) {
                            ForEach(Weekday.mondayFirst, id: \.self) { Text(Weekday.name($0)).tag($0) }
                        }
                        .labelsHidden()
                    }
                    Divider()
                    TimeOfDayPicker(title: "Time", hour: $draft.reminders.weighInHour, minute: $draft.reminders.weighInMinute)
                }
            }
            .cardStyle()
        }
        .animation(.snappy, value: draft.reminders.weighInEnabled)
    }
}
