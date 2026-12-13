import Foundation

protocol NetworkFetching: Sendable {
    func fetch(url: URL) async throws -> Data
}

struct NetworkClient: NetworkFetching {
    private enum NetworkError: LocalizedError {
        case invalidResponse
        case unexpectedStatus(Int)
        case emptyResponse

        var errorDescription: String? {
            switch self {
            case .invalidResponse:
                return "Сервер вернул неизвестный ответ."
            case .unexpectedStatus(let status):
                return "Сервер вернул HTTP \(status)."
            case .emptyResponse:
                return "Сервер вернул пустой ответ."
            }
        }
    }

    func fetch(url: URL) async throws -> Data {
        let request = URLRequest(url: url, timeoutInterval: 15)
        let (data, response) = try await URLSession.shared.data(for: request)

        guard let response = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }
        guard (200..<300).contains(response.statusCode) else {
            throw NetworkError.unexpectedStatus(response.statusCode)
        }
        guard !data.isEmpty else { throw NetworkError.emptyResponse }
        return data
    }
}
