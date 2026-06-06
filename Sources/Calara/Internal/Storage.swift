import Foundation

final class Storage: @unchecked Sendable {
    static let shared = Storage()

    private let defaults: UserDefaults
    private let lock = NSLock()

    private static let tokenKey = "app.calara.attributionToken"
    private static let pendingKey = "app.calara.pendingJws"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    var attributionToken: String? {
        get { defaults.string(forKey: Self.tokenKey) }
        set { defaults.set(newValue, forKey: Self.tokenKey) }
    }

    func appendPending(jws: String) {
        lock.lock(); defer { lock.unlock() }
        var pending = defaults.stringArray(forKey: Self.pendingKey) ?? []
        if pending.count >= 64 { pending.removeFirst(pending.count - 63) }
        pending.append(jws)
        defaults.set(pending, forKey: Self.pendingKey)
    }

    func drainPending() -> [String] {
        lock.lock(); defer { lock.unlock() }
        let pending = defaults.stringArray(forKey: Self.pendingKey) ?? []
        defaults.removeObject(forKey: Self.pendingKey)
        return pending
    }
}
