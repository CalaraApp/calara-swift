import Foundation

struct Client {
    let baseURL: URL
    let apiKey: String

    private var session: URLSession {
        let cfg = URLSessionConfiguration.ephemeral
        cfg.timeoutIntervalForRequest = 15
        cfg.timeoutIntervalForResource = 30
        return URLSession(configuration: cfg)
    }

    struct LaunchRequest: Encodable {
        let locale: String
        let timezone: String
        let ua_class: String
    }

    struct LaunchResponse: Decodable {
        let attribution_token: String
        let attributed: Bool
    }

    func launch(fingerprint: Fingerprint) async throws -> LaunchResponse {
        let body = LaunchRequest(
            locale: fingerprint.locale,
            timezone: fingerprint.timezone,
            ua_class: fingerprint.uaClass
        )
        return try await post(path: "/api/v1/attribution/launch", body: body)
    }

    struct TransactionRequest: Encodable {
        let attribution_token: String
        let jws: String
    }

    struct TransactionResponse: Decodable {
        let recorded: Bool?
        let reason: String?
    }

    @discardableResult
    func report(attributionToken: String, jws: String) async throws -> TransactionResponse {
        let body = TransactionRequest(attribution_token: attributionToken, jws: jws)
        return try await post(path: "/api/v1/transaction", body: body)
    }

    private func post<Body: Encodable, Response: Decodable>(
        path: String,
        body: Body
    ) async throws -> Response {
        let url = baseURL.appendingPathComponent(path)
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.httpBody = try JSONEncoder().encode(body)

        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw ClientError.transport }
        guard (200..<300).contains(http.statusCode) else {
            throw ClientError.http(status: http.statusCode, body: data)
        }
        return try JSONDecoder().decode(Response.self, from: data)
    }
}

enum ClientError: Error {
    case transport
    case http(status: Int, body: Data)
}
