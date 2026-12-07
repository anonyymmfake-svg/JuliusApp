import SwiftUI
import UserNotifications

final class NotificationDelegate: NSObject, UNUserNotificationCenterDelegate {
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .sound]
    }
}

@main
struct JuliusApp: App {
    private let notificationDelegate = NotificationDelegate()
    @StateObject private var lockManager = AppLockManager()
    @Environment(\.scenePhase) private var scenePhase

    init() {
        UNUserNotificationCenter.current().delegate = notificationDelegate
    }

    var body: some Scene {
        WindowGroup {
            ZStack {
                ContentView(lockManager: lockManager)
                    .blur(radius: shouldObscureContent ? 18 : 0)
                    .allowsHitTesting(!shouldShowLockScreen)

                if shouldShowLockScreen {
                    LockScreenView(lockManager: lockManager)
                        .transition(.opacity)
                }
            }
            .animation(.easeInOut(duration: 0.2), value: shouldShowLockScreen)
            .onAppear {
                if lockManager.isLockEnabled && !lockManager.isUnlocked {
                    lockManager.authenticate()
                }
            }
            .onChange(of: scenePhase) { newPhase in
                switch newPhase {
                case .background:
                    lockManager.lockIfNeeded()
                case .active:
                    if lockManager.isLockEnabled && !lockManager.isUnlocked {
                        lockManager.authenticate()
                    }
                default:
                    break
                }
            }
        }
    }

    private var shouldShowLockScreen: Bool {
        lockManager.isLockEnabled && !lockManager.isUnlocked
    }

    private var shouldObscureContent: Bool {
        shouldShowLockScreen || (lockManager.isLockEnabled && scenePhase != .active)
    }
}

private struct LockScreenView: View {
    @ObservedObject var lockManager: AppLockManager

    var body: some View {
        ZStack {
            Color(.systemBackground)
                .ignoresSafeArea()

            VStack(spacing: 22) {
                ZStack {
                    Circle()
                        .fill(Color.accentColor.opacity(0.15))
                        .frame(width: 96, height: 96)
                    Image(systemName: lockManager.biometryIconName)
                        .font(.system(size: 42, weight: .medium))
                        .foregroundStyle(Color.accentColor)
                }

                VStack(spacing: 6) {
                    Text("Julius APP ist gesperrt")
                        .font(.title2.weight(.bold))
                    Text("Entsperre die App mit \(lockManager.biometryDisplayName).")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }

                if let error = lockManager.errorMessage {
                    Text(error)
                        .font(.footnote)
                        .foregroundStyle(.red)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                }

                Button {
                    lockManager.authenticate()
                } label: {
                    Label(
                        "Mit \(lockManager.biometryDisplayName) entsperren",
                        systemImage: lockManager.biometryIconName
                    )
                    .font(.headline)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 14)
                    .background(Color.accentColor)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .disabled(lockManager.isAuthenticating)
                .padding(.top, 8)
            }
            .padding(24)
        }
    }
}
