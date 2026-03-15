import Foundation
import LocalAuthentication

@MainActor
final class AuthViewModel: ObservableObject {
    @Published private(set) var sessionState: AuthSessionState = .locked
    @Published private(set) var statusMessage: String = "Authenticate to unlock secure notes."
    @Published private(set) var errorMessage: String?
    @Published private(set) var biometryLabel: String = "Unavailable"
    @Published private(set) var canAuthenticate: Bool = false
    @Published var secureNote: String = "LocalAuthentication protects this note and keeps it hidden while locked."

    private let authenticator: BiometricAuthenticating

    init(authenticator: BiometricAuthenticating) {
        self.authenticator = authenticator
        refreshAvailability()
    }

    func refreshAvailability() {
        let availability = authenticator.availability()
        canAuthenticate = availability.isAvailable
        biometryLabel = biometryTitle(for: availability.biometryType)

        if availability.isAvailable {
            if sessionState == .unavailable {
                sessionState = .locked
            }
            statusMessage = sessionState == .unlocked
                ? "Secure content is unlocked."
                : "Ready to authenticate with \(biometryLabel)."
            errorMessage = nil
        } else {
            sessionState = .unavailable
            statusMessage = availability.failureReason ?? "Authentication is unavailable on this device."
        }
    }

    func authenticate() async {
        guard canAuthenticate else {
            refreshAvailability()
            return
        }

        sessionState = .authenticating
        statusMessage = "Requesting authentication..."
        errorMessage = nil

        do {
            _ = try await authenticator.authenticate(reason: "Authenticate to unlock secure notes.")
            sessionState = .unlocked
            statusMessage = "Authentication succeeded. Secure content unlocked."
        } catch let error as AuthenticationError {
            sessionState = .locked
            handleAuthError(error)
        } catch {
            sessionState = .locked
            errorMessage = error.localizedDescription
            statusMessage = "Authentication failed."
        }
    }

    func lock() {
        sessionState = .locked
        statusMessage = "Secure content locked."
        errorMessage = nil
    }

    private func handleAuthError(_ error: AuthenticationError) {
        switch error {
        case .cancelled:
            statusMessage = "Authentication cancelled."
            errorMessage = nil
        case .failed, .notAvailable, .unknown:
            statusMessage = "Authentication failed."
            errorMessage = error.localizedDescription
        }
    }

    private func biometryTitle(for type: LABiometryType) -> String {
        switch type {
        case .faceID:
            return "Face ID"
        case .touchID:
            return "Touch ID"
        default:
            return "Device Authentication"
        }
    }
}
