# Local Auth Vault (`ios-localauthentication-20260315-144334-4bdd28`)

A minimal, runnable SwiftUI iOS app that demonstrates **LocalAuthentication** in a production-leaning MVVM architecture.

## Feature Demonstrated
- Checks LocalAuthentication availability with `LAContext`.
- Authenticates users with `.deviceOwnerAuthentication` (biometrics/passcode).
- Shows a secure note only after successful authentication.
- Handles unavailability, cancellation, and authentication errors with user-friendly messaging.

## Architecture (MVVM)
- `Models`: `AuthSessionState`
- `Services`: `BiometricAuthenticating`, `LocalAuthenticationService`, `AuthenticationError`
- `ViewModels`: `AuthViewModel`
- `Views`: `ContentView`, `StatusCard`, `ErrorBanner`

## Apple Documentation Used
- https://developer.apple.com/documentation/localauthentication
- https://developer.apple.com/documentation/localauthentication/lacontext
- https://developer.apple.com/documentation/localauthentication/lapolicy/deviceownerauthentication

## Run
1. Generate project files:
   ```bash
   xcodegen generate
   ```
2. Open `LocalAuthVault.xcodeproj` and run on an iOS simulator/device.
3. On simulator, enroll biometrics if needed:
   - Features -> Face ID -> Enrolled
   - Trigger matches/non-matches from Features -> Face ID
