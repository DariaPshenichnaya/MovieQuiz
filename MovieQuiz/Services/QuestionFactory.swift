import Foundation

@MainActor
protocol QuestionFactoryProtocol {
    var questionCount: Int { get }
    func loadData()
    func prepareRound()
    func requestNextQuestion(at index: Int)
}

@MainActor
protocol QuestionFactoryDelegate: AnyObject {
    func didLoadDataFromServer()
    func didFailToLoadData(with error: Error)
    func didReceiveNextQuestion(_ question: QuizQuestion)
}

final class QuestionFactory: QuestionFactoryProtocol {
    private enum QuestionError: Error {
        case insufficientMovies
        case unavailableQuestion
    }

    private typealias Film = (imageURL: URL, rating: Double)

    private weak var delegate: QuestionFactoryDelegate?
    private let moviesLoader: MoviesLoading
    private let networkClient = NetworkClient()
    private var movies: [Film] = []
    private var roundMovies: [Film] = []

    let questionCount = 10

    init(moviesLoader: MoviesLoading, delegate: QuestionFactoryDelegate) {
        self.moviesLoader = moviesLoader
        self.delegate = delegate
    }

    func loadData() {
        Task { [weak self, moviesLoader] in
            do {
                let results = try await moviesLoader.loadMovies()
                let films: [Film] = results.compactMap { movie in
                    guard let imageURL = movie.resizedImageURL, imageURL.host != nil,
                          let ratingText = movie.rating, let rating = Double(ratingText),
                          (0...10).contains(rating) else { return nil }
                    return (imageURL, rating)
                }
                guard let self = self else { return }
                guard films.count >= self.questionCount else {
                    throw QuestionError.insufficientMovies
                }
                self.movies = films
                self.delegate?.didLoadDataFromServer()
            } catch {
                self?.delegate?.didFailToLoadData(with: error)
            }
        }
    }

    func prepareRound() {
        roundMovies = Array(movies.shuffled().prefix(questionCount))
    }

    func requestNextQuestion(at index: Int) {
        guard let film = roundMovies[safe: index] else {
            delegate?.didFailToLoadData(with: QuestionError.unavailableQuestion)
            return
        }
        Task { [weak self, networkClient] in
            do {
                let imageData = try await networkClient.fetch(url: film.imageURL)
                let question = QuizQuestion(
                    image: imageData,
                    text: "Рейтинг этого фильма больше, чем 7?",
                    correctAnswer: film.rating > 7)
                self?.delegate?.didReceiveNextQuestion(question)
            } catch {
                self?.delegate?.didFailToLoadData(with: error)
            }
        }
    }
}
