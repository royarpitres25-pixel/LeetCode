import SwiftUI

struct LevelDetailView: View {
    let level: Level
    @State private var currentIndex = 0
    @State private var showQuiz = false

    var body: some View {
        VStack(spacing: 16) {
            ProgressView(value: Double(currentIndex + 1), total: Double(level.facts.count))
                .padding(.horizontal)

            TabView(selection: $currentIndex) {
                ForEach(Array(level.facts.enumerated()), id: \.element.id) { index, fact in
                    FactCardView(fact: fact, index: index, total: level.facts.count)
                        .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))

            if currentIndex == level.facts.count - 1 {
                Button {
                    showQuiz = true
                } label: {
                    Text("Take the quiz")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.accentColor)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .padding(.horizontal)
            } else {
                Button {
                    withAnimation { currentIndex += 1 }
                } label: {
                    Text("Next")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.accentColor.opacity(0.15))
                        .foregroundStyle(Color.accentColor)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .padding(.horizontal)
            }
        }
        .padding(.bottom)
        .navigationTitle(level.title)
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(isPresented: $showQuiz) {
            QuizView(level: level)
        }
    }
}

#Preview {
    NavigationStack {
        LevelDetailView(level: Curriculum.levels[0])
    }
    .environmentObject(ProgressStore())
}
