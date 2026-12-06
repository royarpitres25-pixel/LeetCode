import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var progressStore: ProgressStore
    private let levels = Curriculum.levels

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("AI Academy")
                            .font(.largeTitle.bold())
                        Text("Learn how AI actually works, one level at a time — from the basics to building your own AI-powered app.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 8)
                }
                .listRowSeparator(.hidden)

                ForEach(levels) { level in
                    let unlocked = progressStore.isLevelUnlocked(level, in: levels)
                    NavigationLink(value: level) {
                        LevelRow(
                            level: level,
                            unlocked: unlocked,
                            completed: progressStore.completedLevelIDs.contains(level.id),
                            bestScore: progressStore.bestScores[level.id],
                            totalQuestions: level.quiz.count
                        )
                    }
                    .disabled(!unlocked)
                }
            }
            .navigationTitle("Levels")
            .navigationDestination(for: Level.self) { level in
                LevelDetailView(level: level)
            }
        }
    }
}

private struct LevelRow: View {
    let level: Level
    let unlocked: Bool
    let completed: Bool
    let bestScore: Int?
    let totalQuestions: Int

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: unlocked ? level.systemImage : "lock.fill")
                .font(.title2)
                .foregroundStyle(unlocked ? Color.accentColor : .secondary)
                .frame(width: 32)

            VStack(alignment: .leading, spacing: 2) {
                Text(level.title)
                    .font(.headline)
                Text(level.subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            if completed {
                VStack(alignment: .trailing, spacing: 2) {
                    Image(systemName: "checkmark.seal.fill")
                        .foregroundStyle(.green)
                    if let bestScore {
                        Text("\(bestScore)/\(totalQuestions)")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .opacity(unlocked ? 1 : 0.5)
    }
}

#Preview {
    HomeView()
        .environmentObject(ProgressStore())
}
