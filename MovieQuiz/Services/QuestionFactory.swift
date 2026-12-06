@MainActor
protocol QuestionFactoryProtocol {
    var questionCount: Int { get }
    func requestNextQuestion(at index: Int)
}

@MainActor
protocol QuestionFactoryDelegate: AnyObject {
    func didReceiveNextQuestion(_ question: QuizQuestion)
}

final class QuestionFactory: QuestionFactoryProtocol {
    private weak var delegate: QuestionFactoryDelegate?

    private let films: [(image: String, rating: Double)] = [
        ("The Godfather", 9.2),
        ("The Dark Knight", 9),
        ("Kill Bill", 8.1),
        ("The Avengers", 8),
        ("Deadpool", 8),
        ("The Green Knight", 6.6),
        ("Old", 5.8),
        ("The Ice Age Adventures of Buck Wild", 4.3),
        ("Tesla", 5.1),
        ("Vivarium", 5.8)
    ]

    var questionCount: Int { films.count }

    init(delegate: QuestionFactoryDelegate) {
        self.delegate = delegate
    }

    func requestNextQuestion(at index: Int) {
        guard let film = films[safe: index] else { return }
        let threshold = 6
        let question = QuizQuestion(
            image: film.image,
            text: "Рейтинг этого фильма больше, чем \(threshold)?",
            correctAnswer: film.rating > Double(threshold))
        delegate?.didReceiveNextQuestion(question)
    }
}
