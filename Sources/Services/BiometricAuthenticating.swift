import Foundation
import LocalAuthentication

struct AuthenticationAvailability {
    let isAvailable: Bool
    let biometryType: LABiometryType
    let failureReason: String?
}

@MainActor
protocol BiometricAuthenticating {
    func availability() -> AuthenticationAvailability
    func authenticate(reason: String) async throws -> Bool
}
