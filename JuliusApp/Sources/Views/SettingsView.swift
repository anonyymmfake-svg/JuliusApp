import SwiftUI

struct SettingsView: View {
    @ObservedObject var lockManager: AppLockManager
    @Environment(\.dismiss) private var dismiss

    private var appVersionText: String {
        let short = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "Version \(short) (Build \(build))"
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Toggle(
                        isOn: Binding(
                            get: { lockManager.isLockEnabled },
                            set: { lockManager.setLockEnabled($0) }
                        )
                    ) {
                        Label(
                            "Mit \(lockManager.biometryDisplayName) schützen",
                            systemImage: lockManager.biometryIconName
                        )
                    }

                    if lockManager.isLockEnabled {
                        Button {
                            dismiss()
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                                lockManager.lockNow()
                            }
                        } label: {
                            Label("App jetzt sperren", systemImage: "lock.fill")
                        }
                    }
                } header: {
                    Text("Sicherheit")
                } footer: {
                    Text("Wenn aktiviert, wird Julius APP beim Öffnen und nach dem Wechsel in den Hintergrund automatisch gesperrt. Falls \(lockManager.biometryDisplayName) nicht erkannt wird, funktioniert dein iPhone-Code als Fallback.")
                }

                if let error = lockManager.errorMessage {
                    Section {
                        Text(error)
                            .font(.footnote)
                            .foregroundStyle(.red)
                    }
                }

                Section("Über Julius APP") {
                    HStack {
                        Text("App-Version")
                        Spacer()
                        Text(appVersionText)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("Einstellungen")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Fertig") {
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
}
