import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var store: AppStore
    @State private var showReassess = false
    @State private var showReset = false

    var body: some View {
        let profile = store.profile ?? UserProfile()
        let schedule = profile.schedule
        let plan = store.plan
        let ordered = store.orderedWorkoutWeekdays

        Form {
            Section {
                Picker("Days per week", selection: Binding(
                    get: { schedule.daysPerWeek },
                    set: { days in store.updateProfile { $0.schedule = WorkoutSchedule.defaults(for: days) } }
                )) {
                    Text("3 days").tag(3)
                    Text("5 days").tag(5)
                }
                .pickerStyle(.segmented)

                VStack(alignment: .leading, spacing: 10) {
                    Text("Training days")
                    WeekdayPicker(selection: store.binding(\.schedule.weekdays), limit: schedule.daysPerWeek)
                    if schedule.weekdays.count != schedule.daysPerWeek {
                        Text("Pick \(schedule.daysPerWeek) days to cover the whole plan.")
                            .font(.caption).foregroundStyle(.orange)
                    }
                }
                .padding(.vertical, 4)

                if !plan.isEmpty {
                    ForEach(Array(ordered.enumerated()), id: \.element) { i, weekday in
                        LabeledContent(Weekday.name(weekday), value: plan[i % plan.count].title)
                    }
                }

                Picker("Level", selection: store.binding(\.level)) {
                    ForEach(Level.allCases) { Text($0.label).tag($0) }
                }
                Button("Retake strength assessment") { showReassess = true }
            } header: {
                Text("Workout plan")
            }

            Section {
                Toggle("Workout reminders", isOn: reminderToggle(\.reminders.workoutEnabled))
                if profile.reminders.workoutEnabled {
                    TimeOfDayPicker(title: "Reminder time",
                                    hour: store.binding(\.reminders.workoutHour),
                                    minute: store.binding(\.reminders.workoutMinute))
                }
                LabeledContent {
                    Text("Coming soon").foregroundStyle(.secondary)
                } label: {
                    Label("Alarms", systemImage: "alarm")
                }
            } header: {
                Text("Reminders")
            } footer: {
                Text("A notification arrives on each training day at this time.")
            }

            Section("Weekly weigh-in") {
                Toggle("Weigh-in reminder", isOn: reminderToggle(\.reminders.weighInEnabled))
                if profile.reminders.weighInEnabled {
                    Picker("Day", selection: store.binding(\.reminders.weighInWeekday)) {
                        ForEach(Weekday.mondayFirst, id: \.self) { Text(Weekday.name($0)).tag($0) }
                    }
                    TimeOfDayPicker(title: "Time",
                                    hour: store.binding(\.reminders.weighInHour),
                                    minute: store.binding(\.reminders.weighInMinute))
                }
            }

            Section("Coach") {
                Picker("Animation coach", selection: store.binding(\.gender)) {
                    ForEach(Gender.allCases) { Text($0.label).tag($0) }
                }
            }

            Section {
                Button("Reset all data", role: .destructive) { showReset = true }
            }
        }
        .navigationTitle("Settings")
        .sheet(isPresented: $showReassess) { ReassessView() }
        .confirmationDialog("Reset everything?", isPresented: $showReset, titleVisibility: .visible) {
            Button("Reset all data", role: .destructive) { store.resetAll() }
        } message: {
            Text("This deletes your profile, workouts, records and measurements.")
        }
    }

    private func reminderToggle(_ keyPath: WritableKeyPath<UserProfile, Bool>) -> Binding<Bool> {
        Binding(
            get: { store.profile?[keyPath: keyPath] ?? false },
            set: { on in
                store.updateProfile { $0[keyPath: keyPath] = on }
                if on {
                    Task {
                        await NotificationScheduler.requestAuthorization()
                        store.rescheduleNotifications()
                    }
                }
            }
        )
    }
}

private struct ReassessView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss
    @State private var assessment = Assessment()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    AssessmentFields(assessment: $assessment)
                    Text("Skills").font(.headline).padding(.top, 8)
                    SkillGrid(selection: $assessment.skills)
                    HStack {
                        Text("Your level").font(.headline)
                        Spacer()
                        LevelBadge(level: assessment.level)
                    }
                    .cardStyle()
                }
                .padding(16)
            }
            .navigationTitle("Strength check")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        store.saveAssessment(assessment)
                        dismiss()
                    }
                }
            }
            .onAppear { assessment = store.profile?.assessment ?? Assessment() }
        }
    }
}
