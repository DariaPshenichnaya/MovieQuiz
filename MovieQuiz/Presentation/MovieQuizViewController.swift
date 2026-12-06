import UIKit

final class MovieQuizViewController: UIViewController {
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        questionFactory.requestNextQuestion(at: currentQuestionIndex)
    }

    private func setupUI() {
        imageView.layer.cornerRadius = 20
        imageView.layer.masksToBounds = true
    }
    
    @IBOutlet private var imageView: UIImageView!
    @IBOutlet private var textLabel: UILabel!
    @IBOutlet private var counterLabel: UILabel!
    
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
    private lazy var questionFactory: QuestionFactoryProtocol = QuestionFactory(delegate: self)
    private let alertPresenter = ResultAlertPresenter()
    private let statisticService: StatisticServiceProtocol = StatisticService()

    private struct QuizStepViewModel {
        let image: UIImage
        let question: String
        let questionNumber: String
    }
    private func convert(model: QuizQuestion) -> QuizStepViewModel {
        let questionStep = QuizStepViewModel(
            image: UIImage(named: model.image) ?? UIImage(),
            question: model.text,
            questionNumber: "\(currentQuestionIndex + 1)/\(questionFactory.questionCount)")
        return questionStep
    }
    private func show(quiz step: QuizStepViewModel) {
        isShowingAnswer = false
        imageView.image = step.image
        textLabel.text = step.question
        counterLabel.text = step.questionNumber
        imageView.layer.borderWidth = 0
        imageView.layer.borderColor = UIColor.clear.cgColor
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
            questionFactory.requestNextQuestion(at: currentQuestionIndex)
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
            guard let self = self else { return }
            self.currentQuestionIndex = 0
            self.correctAnswers = 0
            self.questionFactory.requestNextQuestion(at: self.currentQuestionIndex)
        }

        alertPresenter.show(in: self, model: model)
    }
}

extension MovieQuizViewController: QuestionFactoryDelegate {
    func didReceiveNextQuestion(_ question: QuizQuestion) {
        currentQuestion = question
        show(quiz: convert(model: question))
    }
}
