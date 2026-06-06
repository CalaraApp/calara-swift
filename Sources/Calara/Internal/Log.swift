import Foundation

enum Log {
    static func info(_ message: String) {
        print("[Calara] \(message)")
    }
    static func notice(_ message: String) {
        print("[Calara] \(message)")
    }
    static func error(_ message: String) {
        print("[Calara] ERROR: \(message)")
    }
}
