import SwiftUI

struct MeasurementsView: View {
    @EnvironmentObject private var store: AppStore
    @State private var height: Double = 170
    @State private var weight: Double = 70
    @State private var saved = false
    @State private var selection: Date?

    var body: some View {
        let entries = store.measurements
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                MeasureSlider(title: "Height", value: $height, range: 120...220, step: 1, format: "%.0f cm")
                MeasureSlider(title: "Weight", value: $weight, range: 30...200, step: 0.1, format: "%.1f kg")
                BMICard(heightCm: height, weightKg: weight)

                Button {
                    store.addMeasurement(weightKg: (weight * 10).rounded() / 10, heightCm: height.rounded())
                    saved = true
                    Haptics.success()
                } label: {
                    Label(saved ? "Saved" : "Save measurement", systemImage: saved ? "checkmark" : "square.and.arrow.down")
                }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(saved)

                if entries.count > 0 {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Weight trend").font(.headline)
                        if entries.count > 1 {
                            TrendChart(points: entries.map { ChartPoint(date: $0.date, value: $0.weightKg) },
                                       selection: $selection, label: "kg") { String(format: "%.1f kg", $0) }
                                .frame(height: 200)
                                .padding(.top, 8)
                        } else {
                            Text("Log your weight again next week to see a trend.")
                                .font(.subheadline).foregroundStyle(.secondary)
                        }
                    }
                    .cardStyle()

                    VStack(alignment: .leading, spacing: 0) {
                        Text("History").font(.headline).padding(.bottom, 6)
                        ForEach(entries.reversed()) { entry in
                            HStack {
                                Text(entry.date.formatted(date: .abbreviated, time: .omitted))
                                Spacer()
                                Text(String(format: "%.1f kg · %.0f cm", entry.weightKg, entry.heightCm))
                                    .monospacedDigit()
                                    .foregroundStyle(.secondary)
                            }
                            .font(.subheadline)
                            .padding(.vertical, 9)
                            .contentShape(Rectangle())
                            .contextMenu {
                                Button("Delete", systemImage: "trash", role: .destructive) { store.deleteMeasurement(entry.id) }
                            }
                            Divider()
                        }
                        Text("Long-press an entry to delete it.").font(.caption2).foregroundStyle(.tertiary).padding(.top, 6)
                    }
                    .cardStyle()
                }
            }
            .padding(16)
        }
        .navigationTitle("Measurements")
        .onAppear {
            if let p = store.profile {
                height = p.heightCm
                weight = p.weightKg
            }
        }
        .onChange(of: height) { saved = false }
        .onChange(of: weight) { saved = false }
    }
}
