import Foundation

protocol MoviesLoading {
    func loadMovies() async throws -> [MostPopularMovie]
}

struct MoviesLoader: MoviesLoading {
    private enum Chart: String {
        case topRated = "/api/Top-250-Movies"
        case popular = "/api/Most-Popular-Movies"
    }

    private enum LoadingError: Error {
        case missingAPIKey
        case invalidURL
        case unavailableChart
    }

    private let networkClient: NetworkFetching
    private let apiKey: String?

    init(
        networkClient: NetworkFetching = NetworkClient(),
        apiKey: String? = ProcessInfo.processInfo.environment["IMDB_API_KEY"]
    ) {
        self.networkClient = networkClient
        self.apiKey = apiKey?.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    func loadMovies() async throws -> [MostPopularMovie] {
        guard let apiKey = apiKey, !apiKey.isEmpty else { throw LoadingError.missingAPIKey }

        async let topRated = load(chart: .topRated, apiKey: apiKey)
        async let popular = load(chart: .popular, apiKey: apiKey)
        let (topRatedMovies, popularMovies) = try await (topRated, popular)

        var seenIDs = Set<String>()
        return (topRatedMovies + popularMovies).filter { seenIDs.insert($0.id).inserted }
    }

    private func load(chart: Chart, apiKey: String) async throws -> [MostPopularMovie] {
        var components = URLComponents()
        components.scheme = "https"
        components.host = "tv-api.com"
        components.path = chart.rawValue
        components.queryItems = [URLQueryItem(name: "apikey", value: apiKey)]
        guard let url = components.url else { throw LoadingError.invalidURL }

        let data = try await networkClient.fetch(url: url)
        let response = try JSONDecoder().decode(MostPopularMovies.self, from: data)
        guard response.errorMessage?.isEmpty != false,
              let items = response.items, !items.isEmpty else {
            throw LoadingError.unavailableChart
        }
        return items
    }
}
