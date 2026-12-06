import Foundation
import Combine

final class ProgressStore: ObservableObject {
    @Published private(set) var completedLevelIDs: Set<Int>
    @Published private(set) var bestScores: [Int: Int]

    private let completedKey = "aiacademy.completedLevelIDs"
    private let scoresKey = "aiacademy.bestScores"

    init() {
        let defaults = UserDefaults.standard
        if let saved = defaults.array(forKey: completedKey) as? [Int] {
            completedLevelIDs = Set(saved)
        } else {
            completedLevelIDs = []
        }
        if let savedScores = defaults.dictionary(forKey: scoresKey) as? [String: Int] {
            var converted: [Int: Int] = [:]
            for (key, value) in savedScores {
                if let intKey = Int(key) {
                    converted[intKey] = value
                }
            }
            bestScores = converted
        } else {
            bestScores = [:]
        }
    }

    func isLevelUnlocked(_ level: Level, in levels: [Level]) -> Bool {
        guard let index = levels.firstIndex(of: level) else { return true }
        if index == 0 { return true }
        return completedLevelIDs.contains(levels[index - 1].id)
    }

    func markCompleted(_ levelID: Int, score: Int) {
        completedLevelIDs.insert(levelID)
        let previousBest = bestScores[levelID] ?? 0
        bestScores[levelID] = max(previousBest, score)
        persist()
    }

    private func persist() {
        let defaults = UserDefaults.standard
        defaults.set(Array(completedLevelIDs), forKey: completedKey)
        var stringKeyed: [String: Int] = [:]
        for (key, value) in bestScores {
            stringKeyed[String(key)] = value
        }
        defaults.set(stringKeyed, forKey: scoresKey)
    }
}
