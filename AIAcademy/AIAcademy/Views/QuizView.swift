import SwiftUI

struct QuizView: View {
    let level: Level
    @EnvironmentObject private var progressStore: ProgressStore
    @Environment(\.dismiss) private var dismiss

    @State private var currentQuestionIndex = 0
    @State private var selectedOptionID: Int?
    @State private var score = 0
    @State private var showExplanation = false
    @State private var finished = false

    private var question: QuizQuestion { level.quiz[currentQuestionIndex] }

    var body: some View {
        Group {
            if finished {
                resultView
            } else {
                quizBody
            }
        }
        .navigationTitle("Quiz")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(finished)
    }

    private var quizBody: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Question \(currentQuestionIndex + 1) of \(level.quiz.count)")
                .font(.caption)
                .foregroundStyle(.secondary)

            Text(question.prompt)
                .font(.title3.weight(.semibold))
                .fixedSize(horizontal: false, vertical: true)

            VStack(spacing: 12) {
                ForEach(question.options) { option in
                    optionButton(option)
                }
            }

            if showExplanation {
                Text(question.explanation)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(RoundedRectangle(cornerRadius: 12).fill(Color(.secondarySystemBackground)))

                Button(action: advance) {
                    Text(currentQuestionIndex == level.quiz.count - 1 ? "See results" : "Next question")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.accentColor)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
            }

            Spacer()
        }
        .padding()
    }

    private func optionButton(_ option: QuizOption) -> some View {
        let isSelected = selectedOptionID == option.id
        let isCorrect = option.id == question.correctOptionID

        return Button {
            guard selectedOptionID == nil else { return }
            selectedOptionID = option.id
            if isCorrect { score += 1 }
            showExplanation = true
        } label: {
            HStack {
                Text(option.text)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if showExplanation && (isSelected || isCorrect) {
                    Image(systemName: isCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .foregroundStyle(isCorrect ? .green : .red)
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(backgroundColor(isSelected: isSelected, isCorrect: isCorrect))
            )
            .foregroundStyle(.primary)
        }
        .buttonStyle(.plain)
        .disabled(showExplanation)
    }

    private func backgroundColor(isSelected: Bool, isCorrect: Bool) -> Color {
        guard showExplanation else { return Color(.secondarySystemBackground) }
        if isCorrect { return Color.green.opacity(0.15) }
        if isSelected { return Color.red.opacity(0.15) }
        return Color(.secondarySystemBackground)
    }

    private func advance() {
        if currentQuestionIndex == level.quiz.count - 1 {
            progressStore.markCompleted(level.id, score: score)
            finished = true
        } else {
            currentQuestionIndex += 1
            selectedOptionID = nil
            showExplanation = false
        }
    }

    private var resultView: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: score == level.quiz.count ? "star.fill" : "checkmark.seal.fill")
                .font(.system(size: 60))
                .foregroundStyle(Color.accentColor)
            Text("\(score) / \(level.quiz.count)")
                .font(.largeTitle.bold())
            Text(resultMessage)
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            Spacer()
            Button {
                dismiss()
            } label: {
                Text("Back to level")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.accentColor)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            }
            .padding(.horizontal)
            .padding(.bottom)
        }
    }

    private var resultMessage: String {
        let total = level.quiz.count
        if score == total {
            return "Perfect score — this level is complete and the next one just unlocked."
        }
        if score >= total / 2 {
            return "Nice work — the next level just unlocked. You can revisit this one anytime from the Levels tab."
        }
        return "You've unlocked the next level. Consider replaying this one — repetition is how the facts stick."
    }
}

#Preview {
    NavigationStack {
        QuizView(level: Curriculum.levels[0])
    }
    .environmentObject(ProgressStore())
}
