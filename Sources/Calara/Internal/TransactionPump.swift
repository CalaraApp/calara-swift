import Foundation
import StoreKit

enum TransactionPump {

    static func observeUpdates(client: Client, token: String, storage: Storage) async {
        for await result in Transaction.updates {
            await send(client: client, token: token, jws: result.jwsRepresentation, storage: storage)
        }
    }

    static func drainPending(client: Client, token: String, storage: Storage) async {
        let pending = storage.drainPending()
        for jws in pending {
            await send(client: client, token: token, jws: jws, storage: storage)
        }
    }

    private static func send(
        client: Client,
        token: String,
        jws: String,
        storage: Storage
    ) async {
        let delays: [UInt64] = [0, 2_000_000_000, 8_000_000_000]
        for delay in delays {
            if delay > 0 { try? await Task.sleep(nanoseconds: delay) }
            do {
                _ = try await client.report(attributionToken: token, jws: jws)
                return
            } catch ClientError.http(let status, _) where (400..<500).contains(status) {
                return
            } catch {
                continue
            }
        }
        storage.appendPending(jws: jws)
    }
}
