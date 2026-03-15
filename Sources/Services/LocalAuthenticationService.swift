import Foundation
import LocalAuthentication

@MainActor
final class LocalAuthenticationService: BiometricAuthenticating {
    func availability() -> AuthenticationAvailability {
        let context = LAContext()
        var error: NSError?
        let isAvailable = context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error)

        return AuthenticationAvailability(
            isAvailable: isAvailable,
            biometryType: context.biometryType,
            failureReason: mapAvailabilityError(error).errorDescription
        )
    }

    func authenticate(reason: String) async throws -> Bool {
        let context = LAContext()
        context.localizedCancelTitle = "Cancel"

        var authError: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &authError) else {
            throw mapAvailabilityError(authError)
        }

        do {
            return try await evaluate(
                context: context,
                policy: .deviceOwnerAuthentication,
                reason: reason
            )
        } catch let error as AuthenticationError {
            throw error
        } catch let error as LAError {
            throw mapPolicyError(error)
        } catch {
            throw AuthenticationError.unknown(error.localizedDescription)
        }
    }

    private func evaluate(context: LAContext, policy: LAPolicy, reason: String) async throws -> Bool {
        try await withCheckedThrowingContinuation { continuation in
            context.evaluatePolicy(policy, localizedReason: reason) { success, error in
                if let error {
                    if let localAuthError = error as? LAError {
                        continuation.resume(throwing: self.mapPolicyError(localAuthError))
                    } else {
                        continuation.resume(throwing: AuthenticationError.unknown(error.localizedDescription))
                    }
                    return
                }

                continuation.resume(returning: success)
            }
        }
    }

    private func mapAvailabilityError(_ error: NSError?) -> AuthenticationError {
        guard let error else {
            return .unknown("Authentication is currently unavailable.")
        }

        guard let localError = error as? LAError else {
            return .notAvailable(error.localizedDescription)
        }

        switch localError.code {
        case .biometryNotEnrolled:
            return .notAvailable("Biometrics are not enrolled on this device.")
        case .biometryNotAvailable:
            return .notAvailable("Biometrics are not available on this device.")
        case .passcodeNotSet:
            return .notAvailable("A device passcode must be set before authentication can be used.")
        default:
            return .notAvailable(localError.localizedDescription)
        }
    }

    private func mapPolicyError(_ error: LAError) -> AuthenticationError {
        switch error.code {
        case .userCancel, .appCancel, .systemCancel:
            return .cancelled
        case .authenticationFailed:
            return .failed
        default:
            return .unknown(error.localizedDescription)
        }
    }
}
