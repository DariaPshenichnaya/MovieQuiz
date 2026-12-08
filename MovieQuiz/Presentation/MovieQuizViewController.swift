import UIKit

final class MovieQuizViewController: UIViewController {
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        quizContentView.isHidden = true
        loadMovies()
    }

    private func setupUI() {
        imageView.layer.cornerRadius = 20
        imageView.layer.masksToBounds = true
        activityIndicator.color = .ypWhite
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(activityIndicator)
        NSLayoutConstraint.activate([
            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }

    @IBOutlet private var quizContentView: UIStackView!
    @IBOutlet private var imageView: UIImageView!
    @IBOutlet private var textLabel: UILabel!
    @IBOutlet private var counterLabel: UILabel!
    @IBOutlet private var yesButton: UIButton!
    @IBOutlet private var noButton: UIButton!
    
    @IBAction private func yesButtonClicked(_ sender: UIButton) {
        answer(true)
    }
    
    @IBAction private func noButtonClicked(_ sender: UIButton) {
        answer(false)
    }
    
    private var currentQuestionIndex = 0
    private var currentQuestion: QuizQuestion?
    private var correctAnswers = 0
    private var isShowingAnswer = false
    private var hasLoadedMovies = false
    private let activityIndicator = UIActivityIndicatorView(style: .large)
    private lazy var questionFactory: QuestionFactoryProtocol = QuestionFactory(
        moviesLoader: MoviesLoader(), delegate: self)
    private let alertPresenter = ResultAlertPresenter()
    private let statisticService: StatisticServiceProtocol = StatisticService()

    private struct QuizStepViewModel {
        let image: UIImage
        let question: String
        let questionNumber: String
    }
    private func convert(model: QuizQuestion) -> QuizStepViewModel? {
        guard let image = UIImage(data: model.image) else { return nil }
        return QuizStepViewModel(
            image: image,
            question: model.text,
            questionNumber: "\(currentQuestionIndex + 1)/\(questionFactory.questionCount)")
    }
    private func show(quiz step: QuizStepViewModel) {
        isShowingAnswer = false
        imageView.image = step.image
        textLabel.text = step.question
        counterLabel.text = step.questionNumber
        imageView.layer.borderWidth = 0
        imageView.layer.borderColor = UIColor.clear.cgColor
        quizContentView.isHidden = false
        activityIndicator.stopAnimating()
        yesButton.isEnabled = true
        noButton.isEnabled = true
    }

    private func showLoadingIndicator() {
        currentQuestion = nil
        yesButton.isEnabled = false
        noButton.isEnabled = false
        activityIndicator.startAnimating()
    }

    private func loadMovies() {
        showLoadingIndicator()
        questionFactory.loadData()
    }

    private func requestCurrentQuestion() {
        imageView.layer.borderWidth = 0
        showLoadingIndicator()
        questionFactory.requestNextQuestion(at: currentQuestionIndex)
    }

    private func startRound() {
        currentQuestionIndex = 0
        correctAnswers = 0
        questionFactory.prepareRound()
        requestCurrentQuestion()
    }

    private func showNetworkError() {
        activityIndicator.stopAnimating()
        let model = AlertModel(
            title: "Что-то пошло не так(",
            message: "Невозможно загрузить данные",
            buttonText: "Попробовать еще раз"
        ) { [weak self] in
            guard let self = self else { return }
            if self.hasLoadedMovies {
                self.requestCurrentQuestion()
            } else {
                self.loadMovies()
            }
        }
        alertPresenter.show(in: self, model: model)
    }

    private func answer(_ givenAnswer: Bool) {
        guard let currentQuestion = currentQuestion else { return }
        showAnswerResult(isCorrect: givenAnswer == currentQuestion.correctAnswer)
    }

    private func showAnswerResult(isCorrect: Bool) {
        guard !isShowingAnswer else { return }
        isShowingAnswer = true

        if isCorrect {
            correctAnswers += 1
        }
        imageView.layer.borderWidth = 8
        imageView.layer.borderColor = isCorrect ? UIColor.ypGreen.cgColor : UIColor.ypRed.cgColor
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            guard let self = self else { return }
            self.showNextQuestionOrResults()
        }
    }
    private func showNextQuestionOrResults() {
        if currentQuestionIndex == questionFactory.questionCount - 1 {
            showResults()
        } else {
            currentQuestionIndex += 1
            requestCurrentQuestion()
        }
    }
    private func showResults() {
        let questionCount = questionFactory.questionCount
        statisticService.store(correct: correctAnswers, total: questionCount)
        var lines = [
            "Ваш результат: \(correctAnswers)/\(questionCount)",
            "Количество сыгранных квизов: \(statisticService.gamesCount)"
        ]
        if let record = statisticService.bestGame {
            lines.append("Рекорд: \(record.correct)/\(record.total) (\(record.date.dateTimeString))")
        }
        let accuracy = String(format: "%.2f", statisticService.totalAccuracy)
        lines.append("Средняя точность: \(accuracy)%")

        let model = AlertModel(
            title: "Этот раунд окончен!",
            message: lines.joined(separator: "\n"),
            buttonText: "Сыграть еще раз"
        ) { [weak self] in
            self?.startRound()
        }

        alertPresenter.show(in: self, model: model)
    }
}

extension MovieQuizViewController: QuestionFactoryDelegate {
    func didLoadDataFromServer() {
        hasLoadedMovies = true
        startRound()
    }

    func didFailToLoadData(with error: Error) {
        showNetworkError()
    }

    func didReceiveNextQuestion(_ question: QuizQuestion) {
        guard let viewModel = convert(model: question) else {
            showNetworkError()
            return
        }
        currentQuestion = question
        show(quiz: viewModel)
    }
}
