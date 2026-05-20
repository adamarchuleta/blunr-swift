import Foundation

enum BackendError: LocalizedError {
    case invalidResponse
    case server(String)

    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            return "The backend response was invalid."
        case .server(let message):
            return message
        }
    }
}

final class BackendClient {
    private let baseURL: URL
    private let session: URLSession
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    init(baseURL: URL = BackendConfig.baseURL, session: URLSession = .shared) {
        self.baseURL = baseURL
        self.session = session
    }

    func request<Response: Decodable>(
        _ path: String,
        method: String = "GET",
        queryItems: [URLQueryItem] = [],
        body: Encodable? = nil,
        authToken: String? = nil
    ) async throws -> Response {
        let data = try await rawRequest(path, method: method, queryItems: queryItems, body: body, authToken: authToken)
        return try decoder.decode(Response.self, from: data)
    }

    func requestWithoutBody<Response: Decodable>(
        _ path: String,
        method: String = "GET",
        queryItems: [URLQueryItem] = [],
        authToken: String? = nil
    ) async throws -> Response {
        let data = try await rawRequest(path, method: method, queryItems: queryItems, body: nil, authToken: authToken)
        return try decoder.decode(Response.self, from: data)
    }

    private func rawRequest(
        _ path: String,
        method: String,
        queryItems: [URLQueryItem],
        body: Encodable?,
        authToken: String?
    ) async throws -> Data {
        guard var components = URLComponents(url: baseURL.appendingPathComponent(path), resolvingAgainstBaseURL: false) else {
            throw BackendError.invalidResponse
        }
        if !queryItems.isEmpty {
            components.queryItems = queryItems
        }
        guard let url = components.url else {
            throw BackendError.invalidResponse
        }

        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if let authToken, !authToken.isEmpty {
            request.setValue("Bearer \(authToken)", forHTTPHeaderField: "Authorization")
        } else if let token = await SupabaseService.accessToken(), !token.isEmpty {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        } else if let token = SessionStore.load()?.token, !token.isEmpty {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        if let body {
            request.httpBody = try encoder.encode(AnyEncodable(body))
        }

        let (data, response) = try await session.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse else {
            throw BackendError.invalidResponse
        }
        guard (200...299).contains(httpResponse.statusCode) else {
            if let message = try? decoder.decode(ServerErrorResponse.self, from: data).message {
                throw BackendError.server(message)
            }
            throw BackendError.server("Request failed with status \(httpResponse.statusCode).")
        }
        return data
    }
}

private struct ServerErrorResponse: Decodable {
    let error: String?
    let detail: String?

    var message: String {
        detail ?? error ?? "The backend returned an unknown error."
    }
}

private struct AnyEncodable: Encodable {
    private let encodeBody: (Encoder) throws -> Void

    init(_ wrapped: Encodable?) {
        self.encodeBody = { encoder in
            try wrapped?.encode(to: encoder)
        }
    }

    func encode(to encoder: Encoder) throws {
        try encodeBody(encoder)
    }
}
