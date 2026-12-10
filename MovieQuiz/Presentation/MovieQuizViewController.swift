import UIKit

final class MovieQuizViewController: UIViewController {
    @IBOutlet private var quizContentView: UIStackView!
    @IBOutlet private var imageView: UIImageView!
    @IBOutlet private var textLabel: UILabel!
    @IBOutlet private var counterLabel: UILabel!
    @IBOutlet private var yesButton: UIButton!
    @IBOutlet private var noButton: UIButton!

    private let activityIndicator = UIActivityIndicatorView(style: .large)
    private let alertPresenter = ResultAlertPresenter()
    private lazy var presenter = makePresenter()

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        quizContentView.isHidden = true
        presenter.viewDidLoad()
    }

    private func setupUI() {
        imageView.layer.cornerRadius = 20
        imageView.layer.masksToBounds = true
        imageView.isAccessibilityElement = true
        imageView.accessibilityLabel = "Постер фильма"
        imageView.accessibilityIdentifier = "moviePoster"
        counterLabel.accessibilityIdentifier = "indexLabel"
        yesButton.accessibilityIdentifier = "yesButton"
        noButton.accessibilityIdentifier = "noButton"

        activityIndicator.color = .ypWhite
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(activityIndicator)
        NSLayoutConstraint.activate([
            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }

    @IBAction private func yesButtonClicked(_ sender: UIButton) {
        presenter.getAnswer(for: true)
    }

    @IBAction private func noButtonClicked(_ sender: UIButton) {
        presenter.getAnswer(for: false)
    }

    private func makePresenter() -> MovieQuizPresenter {
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("UITesting"),
           let defaults = UserDefaults(suiteName: "ru.yandex.practicum.MovieQuiz.UITests") {
            return MovieQuizPresenter(
                view: self,
                questionFactory: UITestQuestionFactory(),
                statisticService: StatisticService(defaults: defaults))
        }
        #endif
        return MovieQuizPresenter(
            view: self,
            questionFactory: QuestionFactory(moviesLoader: MoviesLoader()),
            statisticService: StatisticService())
    }
}

extension MovieQuizViewController: MovieQuizViewProtocol {
    func show(quiz step: QuizStepViewModel) -> Bool {
        guard let image = UIImage(data: step.image) else { return false }
        imageView.image = image
        textLabel.text = step.question
        counterLabel.text = step.questionNumber
        imageView.layer.borderWidth = 0
        imageView.layer.borderColor = UIColor.clear.cgColor
        quizContentView.isHidden = false
        yesButton.isEnabled = true
        noButton.isEnabled = true
        return true
    }

    func showLoadingIndicator() {
        imageView.layer.borderWidth = 0
        yesButton.isEnabled = false
        noButton.isEnabled = false
        activityIndicator.startAnimating()
    }

    func hideLoadingIndicator() {
        activityIndicator.stopAnimating()
    }

    func showAnswerResult(isCorrect: Bool) {
        imageView.layer.borderWidth = 8
        imageView.layer.borderColor = (isCorrect ? UIColor.ypGreen : .ypRed).cgColor
    }

    func showAlert(_ model: AlertModel) {
        alertPresenter.show(in: self, model: model)
    }
}
