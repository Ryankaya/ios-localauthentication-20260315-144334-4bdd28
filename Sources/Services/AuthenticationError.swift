import Foundation

enum AuthenticationError: LocalizedError {
    case notAvailable(String)
    case cancelled
    case failed
    case unknown(String)

    var errorDescription: String? {
        switch self {
        case .notAvailable(let reason):
            return reason
        case .cancelled:
            return "Authentication was cancelled."
        case .failed:
            return "Authentication failed. Please try again."
        case .unknown(let message):
            return message
        }
    }
}
