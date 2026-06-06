import Foundation

/// Calara — attribute App Store sales to the creators that drove them.
///
///     import Calara
///
///     // In your app's launch entry point:
///     Calara.configure(apiKey: "calara_live_…")
///
/// The SDK does not collect personal data and does not track users.
public enum Calara {

    /// Configure and start the SDK. Idempotent: additional calls are ignored.
    ///
    /// - Parameters:
    ///   - apiKey: Your dev key (`calara_live_…`), from the Calara dashboard.
    ///   - baseURL: Override the API endpoint. Defaults to production.
    public static func configure(
        apiKey: String,
        baseURL: URL = URL(string: "https://calara.app")!
    ) {
        Coordinator.shared.start(apiKey: apiKey, baseURL: baseURL)
    }
}

final class Coordinator: @unchecked Sendable {
    static let shared = Coordinator()

    private let lock = NSLock()
    private var started = false

    func start(apiKey: String, baseURL: URL) {
        lock.lock()
        let alreadyStarted = started
        started = true
        lock.unlock()
        guard !alreadyStarted else { return }

        let client = Client(baseURL: baseURL, apiKey: apiKey)
        let storage = Storage.shared

        Task.detached(priority: .utility) {
            await Self.bootstrap(client: client, storage: storage)
        }
    }

    private static func bootstrap(client: Client, storage: Storage) async {
        let token: String
        if let cached = storage.attributionToken {
            token = cached
        } else {
            do {
                let response = try await client.launch(fingerprint: Fingerprint.collect())
                storage.attributionToken = response.attribution_token
                token = response.attribution_token
            } catch {
                Log.error("attribution failed")
                return
            }
        }

        await TransactionPump.drainPending(client: client, token: token, storage: storage)
        await TransactionPump.observeUpdates(client: client, token: token, storage: storage)
    }
}
