import SwiftUI

struct StepHeader: View {
    let title: String
    var subtitle: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(.largeTitle.bold())
            if let subtitle { Text(subtitle).foregroundStyle(.secondary) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.bottom, 8)
    }
}

struct MeasureSlider: View {
    let title: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let step: Double
    let format: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(title).font(.headline)
                Spacer()
                Button { value = max(range.lowerBound, (value - step).rounded(to: step)) } label: {
                    Image(systemName: "minus.circle.fill").font(.title2)
                }
                .buttonRepeatBehavior(.enabled)
                Text(String(format: format, value))
                    .font(.title3.bold().monospacedDigit())
                    .frame(minWidth: 92)
                Button { value = min(range.upperBound, (value + step).rounded(to: step)) } label: {
                    Image(systemName: "plus.circle.fill").font(.title2)
                }
                .buttonRepeatBehavior(.enabled)
            }
            .buttonStyle(.borderless)
            Slider(value: $value, in: range, step: step)
        }
        .cardStyle()
    }
}

private extension Double {
    func rounded(to step: Double) -> Double { (self / step).rounded() * step }
}

struct NumberStepperRow: View {
    let title: String
    let systemImage: String
    @Binding var value: Int
    var step = 1
    var range: ClosedRange<Int> = 0...200
    var isTime = false

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: systemImage)
                .font(.title3)
                .foregroundStyle(Theme.accent)
                .frame(width: 30)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.headline)
                Text(isTime ? "longest hold" : "max in one set").font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            Button { value = max(range.lowerBound, value - step) } label: {
                Image(systemName: "minus").font(.headline).frame(width: 36, height: 36).background(Circle().fill(Theme.fill))
            }
            .buttonRepeatBehavior(.enabled)
            VStack(spacing: 0) {
                TextField("0", value: Binding(get: { value }, set: { value = min(range.upperBound, max(range.lowerBound, $0)) }), format: .number)
                    .keyboardType(.numberPad)
                    .multilineTextAlignment(.center)
                    .font(.title3.bold().monospacedDigit())
                if isTime {
                    Text("sec").font(.caption2).foregroundStyle(.secondary)
                }
            }
            .frame(width: 58)
            Button { value = min(range.upperBound, value + step) } label: {
                Image(systemName: "plus").font(.headline).frame(width: 36, height: 36).background(Circle().fill(Theme.fill))
            }
            .buttonRepeatBehavior(.enabled)
        }
        .buttonStyle(.borderless)
        .cardStyle(padding: 14)
    }
}

struct AssessmentFields: View {
    @Binding var assessment: Assessment

    var body: some View {
        VStack(spacing: 10) {
            NumberStepperRow(title: "Push-ups", systemImage: "figure.strengthtraining.functional", value: $assessment.pushups, range: 0...150)
            NumberStepperRow(title: "Pull-ups", systemImage: "figure.climbing", value: $assessment.pullups, range: 0...60)
            NumberStepperRow(title: "Dips", systemImage: "figure.cross.training", value: $assessment.dips, range: 0...100)
            NumberStepperRow(title: "Squats", systemImage: "figure.cooldown", value: $assessment.squats, range: 0...300)
            NumberStepperRow(title: "Plank", systemImage: "figure.core.training", value: $assessment.plankSeconds, step: 5, range: 0...600, isTime: true)
        }
    }
}

struct SkillGrid: View {
    @Binding var selection: Set<Skill>

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: 10)], spacing: 10) {
            ForEach(Skill.allCases) { skill in
                let on = selection.contains(skill)
                Button {
                    if on { selection.remove(skill) } else { selection.insert(skill) }
                } label: {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(alignment: .top) {
                            Text(skill.label).font(.subheadline.bold()).multilineTextAlignment(.leading)
                            Spacer(minLength: 4)
                            Image(systemName: on ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(on ? Theme.accent : Color.secondary)
                        }
                        LevelBadge(level: skill.tier)
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, minHeight: 78, alignment: .topLeading)
                    .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(on ? Theme.accent.opacity(0.14) : Theme.card))
                    .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(on ? Theme.accent : Color.clear, lineWidth: 2))
                }
                .buttonStyle(.plain)
            }
        }
    }
}

/// Picks exactly `limit` weekdays; choosing another day when full replaces the oldest pick.
struct WeekdayPicker: View {
    @Binding var selection: [Int]
    let limit: Int

    var body: some View {
        HStack(spacing: 6) {
            ForEach(Weekday.mondayFirst, id: \.self) { weekday in
                let on = selection.contains(weekday)
                Button { toggle(weekday) } label: {
                    Text(String(Weekday.short(weekday).prefix(3)))
                        .font(.subheadline.bold())
                        .frame(maxWidth: .infinity)
                        .frame(height: 46)
                        .foregroundStyle(on ? Color.white : Color.primary)
                        .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(on ? Theme.accent : Theme.fill))
                }
                .buttonStyle(.borderless)
            }
        }
        .sensoryFeedback(.selection, trigger: selection)
    }

    private func toggle(_ weekday: Int) {
        if let i = selection.firstIndex(of: weekday) {
            selection.remove(at: i)
        } else {
            if selection.count >= limit { selection.removeFirst() }
            selection.append(weekday)
        }
    }
}

struct TimeOfDayPicker: View {
    let title: String
    @Binding var hour: Int
    @Binding var minute: Int

    var body: some View {
        DatePicker(title, selection: Binding(
            get: { Calendar.current.date(from: DateComponents(hour: hour, minute: minute)) ?? .now },
            set: { date in
                let c = Calendar.current.dateComponents([.hour, .minute], from: date)
                hour = c.hour ?? 0
                minute = c.minute ?? 0
            }
        ), displayedComponents: .hourAndMinute)
    }
}

struct BMICard: View {
    let heightCm: Double
    let weightKg: Double

    var body: some View {
        let bmi = BMI.value(heightCm: heightCm, weightKg: weightKg)
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Your BMI").font(.subheadline).foregroundStyle(.secondary)
                Text(String(format: "%.1f", bmi))
                    .font(.system(size: 44, weight: .bold, design: .rounded))
                    .contentTransition(.numericText())
                Text(BMI.category(bmi)).font(.headline).foregroundStyle(BMI.color(bmi))
            }
            Spacer()
            Gauge(value: min(max(bmi, 15), 35), in: 15...35) {
                EmptyView()
            } currentValueLabel: {
                Image(systemName: "figure.stand").foregroundStyle(BMI.color(bmi))
            }
            .gaugeStyle(.accessoryCircularCapacity)
            .tint(BMI.color(bmi))
            .scaleEffect(1.4)
            .padding(.trailing, 12)
        }
        .cardStyle()
    }
}
