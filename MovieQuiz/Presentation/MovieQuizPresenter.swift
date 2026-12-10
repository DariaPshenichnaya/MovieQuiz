import Foundation

@MainActor
protocol MovieQuizViewProtocol: AnyObject {
    func showLoadingIndicator()
    func hideLoadingIndicator()
    func show(quiz step: QuizStepViewModel) -> Bool
    func showAnswerResult(isCorrect: Bool)
    func showAlert(_ model: AlertModel)
}

@MainActor
final class MovieQuizPresenter {
    private enum AlertText {
        static let networkErrorTitle = "Что-то пошло не так("
        static let networkErrorMessage = "Невозможно загрузить данные"
        static let retryButton = "Попробовать еще раз"
        static let resultsTitle = "Этот раунд окончен!"
        static let replayButton = "Сыграть еще раз"
        static let resultLabel = "Ваш результат:"
        static let gamesCountLabel = "Количество сыгранных квизов:"
        static let recordLabel = "Рекорд:"
        static let accuracyLabel = "Средняя точность:"
    }

    private weak var view: MovieQuizViewProtocol?
    private let questionFactory: QuestionFactoryProtocol
    private let statisticService: StatisticServiceProtocol

    private var currentQuestionIndex = 0
    private var currentQuestion: QuizQuestion?
    private var correctAnswers = 0
    private var isShowingAnswer = false
    private var hasLoadedMovies = false

    init(
        view: MovieQuizViewProtocol,
        questionFactory: QuestionFactoryProtocol,
        statisticService: StatisticServiceProtocol
    ) {
        self.view = view
        self.questionFactory = questionFactory
        self.statisticService = statisticService
        questionFactory.delegate = self
    }

    func viewDidLoad() {
        loadMovies()
    }

    func getAnswer(for givenAnswer: Bool) {
        guard let currentQuestion = currentQuestion, !isShowingAnswer else { return }
        isShowingAnswer = true

        let isCorrect = givenAnswer == currentQuestion.correctAnswer
        if isCorrect {
            correctAnswers += 1
        }
        view?.showAnswerResult(isCorrect: isCorrect)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            self?.showNextQuestionOrResults()
        }
    }

    func convert(model: QuizQuestion) -> QuizStepViewModel {
        QuizStepViewModel(
            image: model.image,
            question: model.text,
            questionNumber: "\(currentQuestionIndex + 1)/\(questionFactory.questionCount)")
    }

    private func loadMovies() {
        view?.showLoadingIndicator()
        questionFactory.loadData()
    }

    private func requestCurrentQuestion() {
        currentQuestion = nil
        view?.showLoadingIndicator()
        questionFactory.requestNextQuestion(at: currentQuestionIndex)
    }

    private func startRound() {
        currentQuestionIndex = 0
        correctAnswers = 0
        questionFactory.prepareRound()
        requestCurrentQuestion()
    }

    private func showNextQuestionOrResults() {
        if currentQuestionIndex == questionFactory.questionCount - 1 {
            showResults()
        } else {
            currentQuestionIndex += 1
            requestCurrentQuestion()
        }
    }

    private func showNetworkError() {
        view?.hideLoadingIndicator()
        let model = AlertModel(
            title: AlertText.networkErrorTitle,
            message: AlertText.networkErrorMessage,
            buttonText: AlertText.retryButton
        ) { [weak self] in
            guard let self else { return }
            if self.hasLoadedMovies {
                self.requestCurrentQuestion()
            } else {
                self.loadMovies()
            }
        }
        view?.showAlert(model)
    }

    private func showResults() {
        let questionCount = questionFactory.questionCount
        statisticService.store(correct: correctAnswers, total: questionCount)
        var lines = [
            "\(AlertText.resultLabel) \(correctAnswers)/\(questionCount)",
            "\(AlertText.gamesCountLabel) \(statisticService.gamesCount)"
        ]
        if let record = statisticService.bestGame {
            lines.append("\(AlertText.recordLabel) \(record.correct)/\(record.total) (\(record.date.dateTimeString))")
        }
        let accuracy = String(format: "%.2f", statisticService.totalAccuracy)
        lines.append("\(AlertText.accuracyLabel) \(accuracy)%")

        let model = AlertModel(
            title: AlertText.resultsTitle,
            message: lines.joined(separator: "\n"),
            buttonText: AlertText.replayButton
        ) { [weak self] in
            self?.startRound()
        }
        view?.showAlert(model)
    }
}

// MARK: - QuestionFactoryDelegate

extension MovieQuizPresenter: QuestionFactoryDelegate {
    func didLoadDataFromServer() {
        hasLoadedMovies = true
        startRound()
    }

    func didFailToLoadData(with error: Error) {
        showNetworkError()
    }

    func didReceiveNextQuestion(_ question: QuizQuestion) {
        guard let view = view else { return }
        guard view.show(quiz: convert(model: question)) else {
            showNetworkError()
            return
        }
        currentQuestion = question
        isShowingAnswer = false
        view.hideLoadingIndicator()
    }
}
