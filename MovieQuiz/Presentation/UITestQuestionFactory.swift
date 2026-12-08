#if DEBUG
import UIKit

@MainActor
final class UITestQuestionFactory: QuestionFactoryProtocol {
    private enum FixtureError: Error {
        case posterUnavailable
    }

    weak var delegate: QuestionFactoryDelegate?
    let questionCount = 10

    private lazy var questions = ["The Godfather", "The Dark Knight"].compactMap { name -> QuizQuestion? in
        guard let image = UIImage(named: name)?.jpegData(compressionQuality: 0.9) else { return nil }
        return QuizQuestion(image: image, text: "Рейтинг этого фильма больше, чем 7?", correctAnswer: true)
    }

    func loadData() {
        guard questions.count == 2 else {
            delegate?.didFailToLoadData(with: FixtureError.posterUnavailable)
            return
        }
        delegate?.didLoadDataFromServer()
    }

    func prepareRound() {}

    func requestNextQuestion(at index: Int) {
        delegate?.didReceiveNextQuestion(questions[index % questions.count])
    }
}
#endif
