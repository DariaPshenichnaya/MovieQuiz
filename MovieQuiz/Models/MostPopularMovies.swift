import Foundation

struct MostPopularMovies: Codable {
    let errorMessage: String?
    let items: [MostPopularMovie]?
}

struct MostPopularMovie: Codable {
    let id: String
    let title: String
    let rating: String?
    let imageURL: URL?

    var resizedImageURL: URL? {
        guard let imageURL = imageURL,
              imageURL.host == "m.media-amazon.com",
              let suffix = imageURL.absoluteString.range(of: "._") else {
            return imageURL
        }
        let baseURL = imageURL.absoluteString[..<suffix.lowerBound]
        return URL(string: "\(baseURL)._V0_UX600_.jpg") ?? imageURL
    }

    private enum CodingKeys: String, CodingKey {
        case id
        case title = "fullTitle"
        case rating = "imDbRating"
        case imageURL = "image"
    }
}
