import Foundation

struct FactCard: Identifiable, Hashable {
    let id: Int
    let text: String
}

struct QuizOption: Identifiable, Hashable {
    let id: Int
    let text: String
}

struct QuizQuestion: Identifiable, Hashable {
    let id: Int
    let prompt: String
    let options: [QuizOption]
    let correctOptionID: Int
    let explanation: String
}

struct Level: Identifiable, Hashable {
    let id: Int
    let title: String
    let subtitle: String
    let systemImage: String
    let facts: [FactCard]
    let quiz: [QuizQuestion]
}

struct GlossaryTerm: Identifiable, Hashable {
    let id: Int
    let term: String
    let definition: String
}
