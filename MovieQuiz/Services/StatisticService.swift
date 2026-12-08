import Foundation

protocol StatisticServiceProtocol {
    var gamesCount: Int { get }
    var bestGame: GameRecord? { get }
    var totalAccuracy: Double { get }

    func store(correct count: Int, total amount: Int)
}

final class StatisticService: StatisticServiceProtocol {
    private let defaults: UserDefaults

    private enum Key {
        static let gamesCount = "quiz.statistics.gamesCount"
        static let totalCorrect = "quiz.statistics.totalCorrect"
        static let totalQuestions = "quiz.statistics.totalQuestions"
        static let bestGame = "quiz.statistics.bestGame"
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    private(set) var gamesCount: Int {
        get { defaults.integer(forKey: Key.gamesCount) }
        set { defaults.set(newValue, forKey: Key.gamesCount) }
    }

    private var totalCorrect: Int {
        get { defaults.integer(forKey: Key.totalCorrect) }
        set { defaults.set(newValue, forKey: Key.totalCorrect) }
    }

    private var totalQuestions: Int {
        get { defaults.integer(forKey: Key.totalQuestions) }
        set { defaults.set(newValue, forKey: Key.totalQuestions) }
    }

    private(set) var bestGame: GameRecord? {
        get {
            guard let record = defaults.dictionary(forKey: Key.bestGame),
                  let correct = record["correct"] as? Int,
                  let total = record["total"] as? Int,
                  let date = record["date"] as? Date else { return nil }
            return GameRecord(correct: correct, total: total, date: date)
        }
        set {
            let record: [String: Any]? = newValue.map {
                ["correct": $0.correct, "total": $0.total, "date": $0.date]
            }
            defaults.set(record, forKey: Key.bestGame)
        }
    }

    var totalAccuracy: Double {
        guard totalQuestions > 0 else { return 0 }
        return Double(totalCorrect) / Double(totalQuestions) * 100
    }

    func store(correct count: Int, total amount: Int) {
        gamesCount += 1
        totalCorrect += count
        totalQuestions += amount

        if let bestGame = bestGame, count <= bestGame.correct { return }
        bestGame = GameRecord(correct: count, total: amount, date: Date())
    }
}
