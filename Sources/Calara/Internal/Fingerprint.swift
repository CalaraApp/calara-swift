import Foundation
#if canImport(UIKit)
import UIKit
#endif

struct Fingerprint {
    let locale: String
    let timezone: String
    let uaClass: String

    static func collect() -> Fingerprint {
        Fingerprint(
            locale: Locale.current.identifier.replacingOccurrences(of: "_", with: "-"),
            timezone: TimeZone.current.identifier,
            uaClass: buildUaClass()
        )
    }

    private static func buildUaClass() -> String {
        let major = ProcessInfo.processInfo.operatingSystemVersion.majorVersion
        #if canImport(UIKit)
        let device: String
        switch UIDevice.current.userInterfaceIdiom {
        case .pad: device = "ipad"
        case .phone: device = "iphone"
        default: device = "iphone"
        }
        return "ios\(major)_\(device)"
        #else
        return "ios\(major)_iphone"
        #endif
    }
}
