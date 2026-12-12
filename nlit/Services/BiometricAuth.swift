import Foundation
import LocalAuthentication

/// Wraps LocalAuthentication to check for and perform Face ID / Touch ID auth.
final class BiometricAuth {

    static let shared = BiometricAuth()

    /// Whether the device can currently perform biometric authentication.
    func canUseBiometrics() -> Bool {
        let context = LAContext()
        var error: NSError?
        return context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)
    }

    /// The type of biometric authentication available on the device.
    var biometryType: LABiometryType {
        let context = LAContext()
        _ = context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: nil)
        return context.biometryType
    }

    /// Prompts the user for Face ID / Touch ID. Returns `false` if the user
    /// cancels or authentication fails, so the caller can fall back to the
    /// normal login form.
    func authenticate(reason: String) async -> Bool {
        let context = LAContext()
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: nil) else {
            return false
        }
        do {
            try await context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics,
                                            localizedReason: reason)
            return true
        } catch {
            return false
        }
    }
}
