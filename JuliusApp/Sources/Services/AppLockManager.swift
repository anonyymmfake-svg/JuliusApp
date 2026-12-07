import Foundation
import LocalAuthentication

@MainActor
final class AppLockManager: ObservableObject {
    private static let enabledKey = "de.julius.app.faceid.enabled"

    @Published private(set) var isLockEnabled: Bool
    @Published private(set) var isUnlocked: Bool
    @Published private(set) var isAuthenticating = false
    @Published var errorMessage: String?

    init() {
        let saved = UserDefaults.standard.bool(forKey: Self.enabledKey)
        self.isLockEnabled = saved
        self.isUnlocked = !saved
    }

    var biometryDisplayName: String {
        let context = LAContext()
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            return "iPhone-Code"
        }
        switch context.biometryType {
        case .faceID:
            return "Face ID"
        case .touchID:
            return "Touch ID"
        default:
            return "iPhone-Code"
        }
    }

    var biometryIconName: String {
        let context = LAContext()
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            return "lock.shield.fill"
        }
        switch context.biometryType {
        case .faceID:
            return "faceid"
        case .touchID:
            return "touchid"
        default:
            return "lock.shield.fill"
        }
    }

    func lockIfNeeded() {
        guard isLockEnabled else { return }
        isUnlocked = false
        errorMessage = nil
    }

    func lockNow() {
        guard isLockEnabled else { return }
        isUnlocked = false
        errorMessage = nil
    }

    func authenticate() {
        guard isLockEnabled, !isUnlocked, !isAuthenticating else { return }
        isAuthenticating = true
        errorMessage = nil

        let context = LAContext()
        context.localizedFallbackTitle = "Code eingeben"
        var authError: NSError?

        guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &authError) else {
            isAuthenticating = false
            errorMessage = "Face ID / Code ist auf diesem Gerät nicht eingerichtet."
            return
        }

        context.evaluatePolicy(
            .deviceOwnerAuthentication,
            localizedReason: "Julius APP entsperren"
        ) { [weak self] success, error in
            Task { @MainActor in
                guard let self else { return }
                self.isAuthenticating = false
                if success {
                    self.isUnlocked = true
                    self.errorMessage = nil
                } else if let laError = error as? LAError, laError.code == .userCancel || laError.code == .appCancel {
                    self.errorMessage = "Abgebrochen – tippe unten zum erneuten Entsperren."
                } else {
                    self.errorMessage = error?.localizedDescription ?? "Entsperren fehlgeschlagen."
                }
            }
        }
    }

    func setLockEnabled(_ newValue: Bool) {
        guard newValue != isLockEnabled else { return }
        let context = LAContext()
        context.localizedFallbackTitle = "Code eingeben"
        var authError: NSError?

        guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &authError) else {
            errorMessage = "Face ID / Gerätecode ist auf diesem iPhone nicht aktiviert."
            return
        }

        let reason = newValue
            ? "Bestätige \(biometryDisplayName), um Julius APP zu schützen"
            : "Bestätige \(biometryDisplayName), um den App-Schutz zu deaktivieren"

        context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: reason) { [weak self] success, error in
            Task { @MainActor in
                guard let self else { return }
                if success {
                    self.isLockEnabled = newValue
                    UserDefaults.standard.set(newValue, forKey: Self.enabledKey)
                    self.isUnlocked = true
                    self.errorMessage = nil
                } else {
                    self.errorMessage = error?.localizedDescription
                }
            }
        }
    }
}
