#if DEBUG
import UIKit

@MainActor
final class UITestQuestionFactory: QuestionFactoryProtocol {
    private enum FixtureError: Error {
        case posterUnavailable
    }

    weak var delegate: QuestionFactoryDelegate?
    let questionCount = 10
    private let posterNames = ["The Godfather", "The Dark Knight"]
    private let posterCompressionQuality: CGFloat = 0.9

    private lazy var questions = posterNames.compactMap { name -> QuizQuestion? in
        guard let image = UIImage(named: name)?.jpegData(compressionQuality: posterCompressionQuality) else { return nil }
        return QuizQuestion(image: image, text: "Рейтинг этого фильма больше, чем 7?", correctAnswer: true)
    }

    func loadData() {
        guard questions.count == posterNames.count else {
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
