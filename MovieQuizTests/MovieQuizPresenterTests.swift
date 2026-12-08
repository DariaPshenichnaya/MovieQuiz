import Foundation
import XCTest
@testable import MovieQuiz

final class MovieQuizPresenterTests: XCTestCase {
    @MainActor
    func testConvertKeepsPosterAndQuestionAndFormatsCounter() async {
        let view = ViewStub()
        let factory = QuestionFactory(moviesLoader: MoviesLoader(apiKey: nil))
        let presenter = MovieQuizPresenter(
            view: view, questionFactory: factory, statisticService: StatisticService())
        let question = QuizQuestion(image: Data([1, 2, 3]), text: "Проверочный вопрос", correctAnswer: true)

        let result = presenter.convert(model: question)

        XCTAssertEqual(result.image, question.image)
        XCTAssertEqual(result.question, question.text)
        XCTAssertEqual(result.questionNumber, "1/10")
    }

    private final class ViewStub: MovieQuizViewProtocol {
        func showLoadingIndicator() {}
        func hideLoadingIndicator() {}
        func show(quiz step: QuizStepViewModel) -> Bool { true }
        func showAnswerResult(isCorrect: Bool) {}
        func showAlert(_ model: AlertModel) {}
    }
}
