import Foundation
import XCTest
@testable import MovieQuiz

final class MoviesLoaderTests: XCTestCase {
    func testLoadsBothChartsAndRemovesDuplicateFilms() async throws {
        let client = NetworkClientStub(responses: [
            "/api/Top-250-Movies": Data(Self.topRatedJSON.utf8),
            "/api/Most-Popular-Movies": Data(Self.popularJSON.utf8)
        ])
        let loader = MoviesLoader(networkClient: client, apiKey: "test-key")

        let movies = try await loader.loadMovies()

        XCTAssertEqual(movies.map(\.id), ["tt0111161", "tt1375666"])
        XCTAssertEqual(movies.map(\.title), ["The Shawshank Redemption", "Inception"])
        XCTAssertEqual(movies.map(\.rating), ["9.3", "8.8"])
        XCTAssertEqual(movies.first?.resizedImageURL?.path, "/images/movie._V0_UX600_.jpg")
    }

    func testPropagatesNetworkError() async {
        let loader = MoviesLoader(networkClient: NetworkClientStub(responses: [:]), apiKey: "test-key")

        do {
            _ = try await loader.loadMovies()
            XCTFail("Expected the network error")
        } catch {
            XCTAssertEqual((error as? URLError)?.code, .notConnectedToInternet)
        }
    }

    private struct NetworkClientStub: NetworkFetching {
        let responses: [String: Data]

        func fetch(url: URL) async throws -> Data {
            guard let data = responses[url.path] else { throw URLError(.notConnectedToInternet) }
            return data
        }
    }

    private static let topRatedJSON = """
        {"errorMessage":"","items":[
          {"id":"tt0111161","fullTitle":"The Shawshank Redemption","imDbRating":"9.3",
           "image":"https://m.media-amazon.com/images/movie._V1_Ratio0.6716_AL_.jpg"}
        ]}
        """

    private static let popularJSON = """
        {"errorMessage":"","items":[
          {"id":"tt0111161","fullTitle":"The Shawshank Redemption","imDbRating":"9.3",
           "image":"https://example.com/duplicate.jpg"},
          {"id":"tt1375666","fullTitle":"Inception","imDbRating":"8.8",
           "image":"https://example.com/inception.jpg"}
        ]}
        """
}
