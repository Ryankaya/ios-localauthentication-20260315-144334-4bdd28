import SwiftUI

@main
struct LocalAuthVaultApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView(
                viewModel: AuthViewModel(
                    authenticator: LocalAuthenticationService()
                )
            )
        }
    }
}
