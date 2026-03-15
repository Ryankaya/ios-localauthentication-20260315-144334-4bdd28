import Foundation

enum AuthSessionState {
    case locked
    case authenticating
    case unlocked
    case unavailable

    var title: String {
        switch self {
        case .locked:
            return "Locked"
        case .authenticating:
            return "Authenticating"
        case .unlocked:
            return "Unlocked"
        case .unavailable:
            return "Unavailable"
        }
    }

    var symbolName: String {
        switch self {
        case .locked:
            return "lock.fill"
        case .authenticating:
            return "hourglass"
        case .unlocked:
            return "lock.open.fill"
        case .unavailable:
            return "exclamationmark.triangle.fill"
        }
    }
}
