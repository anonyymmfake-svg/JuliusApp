import SwiftUI

struct ContentView: View {
    @ObservedObject var lockManager: AppLockManager
    @Environment(\.scenePhase) private var scenePhase

    @State private var showSettings = false
    @State private var showActiveTimer = false
    @State private var selectedOption: EggDoneness = EggDoneness.allOptions[1] // Standard: Wachsweich
    @State private var selectedSize: EggSize = .medium
    @State private var selectedTemp: EggStartTemp = .room
    @StateObject private var timerManager = EggTimerManager(
        initialSeconds: EggDoneness.allOptions[1].totalSeconds(size: .medium, startTemp: .room)
    )

    private var currentDuration: Int {
        selectedOption.totalSeconds(size: selectedSize, startTemp: selectedTemp)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    if timerManager.isRunning || timerManager.isFinished {
                        activeTimerResumeBanner
                    }
                    headerBanner
                    donenessSelectorGrid
                    eggDetailAndTimerCard
                    instructionsCard
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 32)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Julius APP")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: lockManager.isLockEnabled ? "lock.fill" : "gearshape.fill")
                    }
                    .accessibilityLabel("Einstellungen")
                }
            }
            .sheet(isPresented: $showSettings) {
                SettingsView(lockManager: lockManager)
            }
            .fullScreenCover(isPresented: $showActiveTimer) {
                ActiveTimerView(
                    timerManager: timerManager,
                    selectedOption: $selectedOption,
                    selectedSize: selectedSize,
                    selectedTemp: selectedTemp,
                    onDismiss: { showActiveTimer = false }
                )
            }
        }
        .onChange(of: selectedOption) { _ in
            timerManager.configure(seconds: currentDuration)
        }
        .onChange(of: selectedSize) { _ in
            timerManager.configure(seconds: currentDuration)
        }
        .onChange(of: selectedTemp) { _ in
            timerManager.configure(seconds: currentDuration)
        }
        .onChange(of: scenePhase) { newPhase in
            if newPhase == .active {
                timerManager.syncAfterForeground()
            }
        }
    }

    // MARK: - Active Timer Resume Banner

    private var activeTimerResumeBanner: some View {
        Button {
            showActiveTimer = true
        } label: {
            HStack(spacing: 12) {
                Image(systemName: timerManager.isFinished ? "checkmark.circle.fill" : "timer")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(timerManager.isFinished ? Color.green : Color(red: 1.0, green: 0.835, blue: 0.118))

                VStack(alignment: .leading, spacing: 2) {
                    Text(timerManager.isFinished ? "Eier sind fertig!" : "Timer läuft (\(selectedOption.title))")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(.white)
                    Text("Tippen für Vollbild-Ansicht")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.65))
                }

                Spacer()

                Text(timerManager.formattedRemaining)
                    .font(.title3.weight(.bold).monospacedDigit())
                    .foregroundStyle(timerManager.isFinished ? Color.green : Color(red: 1.0, green: 0.835, blue: 0.118))
            }
            .padding(14)
            .background(Color(red: 0.168, green: 0.168, blue: 0.172))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    // MARK: - Header Banner

    private var headerBanner: some View {
        HStack(spacing: 12) {
            Image(selectedOption.imageName)
                .resizable()
                .scaledToFill()
                .frame(width: 48, height: 48)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

            VStack(alignment: .leading, spacing: 2) {
                Text("Perfekte Eieruhr")
                    .font(.headline)
                Text("Wähle deinen Gargrad – Timer & Ablauf passen sich automatisch an.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    // MARK: - 4 Egg Options Grid

    private var donenessSelectorGrid: some View {
        let columns = [
            GridItem(.flexible(), spacing: 12),
            GridItem(.flexible(), spacing: 12)
        ]

        return LazyVGrid(columns: columns, spacing: 12) {
            ForEach(EggDoneness.allOptions) { option in
                let isSelected = option.id == selectedOption.id
                let duration = option.totalSeconds(size: selectedSize, startTemp: selectedTemp)

                Button {
                    withAnimation(.spring(response: 0.28, dampingFraction: 0.8)) {
                        selectedOption = option
                    }
                } label: {
                    VStack(spacing: 8) {
                        Image(option.imageName)
                            .resizable()
                            .scaledToFill()
                            .frame(height: 108)
                            .frame(maxWidth: .infinity)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                        VStack(spacing: 2) {
                            Text(option.title)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.primary)

                            Text(EggTimerManager.format(seconds: duration) + " Min")
                                .font(.caption.monospacedDigit().weight(.medium))
                                .foregroundStyle(isSelected ? option.accentColor : .secondary)
                        }
                    }
                    .padding(10)
                    .background(Color(.secondarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(isSelected ? option.accentColor : Color.clear, lineWidth: 2.5)
                    )
                    .shadow(color: isSelected ? option.accentColor.opacity(0.18) : .clear, radius: 8, y: 3)
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - Selected Egg Detail + Timer

    private var eggDetailAndTimerCard: some View {
        VStack(spacing: 18) {
            HStack(spacing: 14) {
                Image(selectedOption.imageName)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 72, height: 72)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                VStack(alignment: .leading, spacing: 4) {
                    Text(selectedOption.title)
                        .font(.title3.weight(.bold))
                    Text(selectedOption.subtitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Label(selectedOption.waterBadge, systemImage: "flame.fill")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(selectedOption.accentColor)
                        .padding(.top, 2)
                }
                Spacer()
            }

            Divider()

            // Size & Start Temperature Controls
            VStack(spacing: 10) {
                HStack {
                    Text("Eiergröße")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.secondary)
                    Spacer()
                    Picker("Größe", selection: $selectedSize) {
                        ForEach(EggSize.allCases) { size in
                            Text(size.rawValue).tag(size)
                        }
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 170)
                    .disabled(timerManager.isRunning)
                }

                HStack {
                    Text("Eier-Start")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.secondary)
                    Spacer()
                    Picker("Starttemperatur", selection: $selectedTemp) {
                        ForEach(EggStartTemp.allCases) { temp in
                            Text(temp.rawValue).tag(temp)
                        }
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 215)
                    .disabled(timerManager.isRunning)
                }
            }

            // Circular Countdown Timer
            ZStack {
                Circle()
                    .stroke(selectedOption.accentColor.opacity(0.16), lineWidth: 14)

                Circle()
                    .trim(from: 0, to: timerManager.progress)
                    .stroke(
                        selectedOption.accentColor,
                        style: StrokeStyle(lineWidth: 14, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .animation(.easeInOut(duration: 0.25), value: timerManager.progress)

                VStack(spacing: 4) {
                    Text(timerManager.formattedRemaining)
                        .font(.system(size: 46, weight: .bold, design: .rounded).monospacedDigit())
                        .foregroundStyle(timerManager.isFinished ? .green : .primary)

                    if timerManager.isFinished {
                        Text("Fertig! Jetzt abschrecken")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.green)
                    } else if timerManager.isRunning {
                        Text("Läuft…")
                            .font(.caption.weight(.medium))
                            .foregroundStyle(selectedOption.accentColor)
                    } else {
                        Text("Bereit (\(selectedSize.label))")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .frame(width: 196, height: 196)
            .padding(.vertical, 6)

            // Action Buttons
            HStack(spacing: 12) {
                Button {
                    if timerManager.isRunning {
                        showActiveTimer = true
                    } else {
                        if timerManager.isFinished {
                            timerManager.reset()
                        }
                        timerManager.start(eggTitle: selectedOption.title)
                        showActiveTimer = true
                    }
                } label: {
                    Label(
                        timerManager.isRunning ? "Vollbild-Timer öffnen" : (timerManager.isFinished ? "Neu starten" : "Timer starten"),
                        systemImage: timerManager.isRunning ? "timer" : "play.fill"
                    )
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(selectedOption.accentColor)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }

                Button {
                    timerManager.reset()
                } label: {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.headline)
                        .frame(width: 52, height: 50)
                        .background(Color(.tertiarySystemGroupedBackground))
                        .foregroundStyle(.primary)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .accessibilityLabel("Zurücksetzen")

                Button {
                    timerManager.addThirtySeconds(eggTitle: selectedOption.title)
                } label: {
                    Text("+30s")
                        .font(.subheadline.weight(.semibold).monospacedDigit())
                        .frame(width: 56, height: 50)
                        .background(Color(.tertiarySystemGroupedBackground))
                        .foregroundStyle(.primary)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .accessibilityLabel("30 Sekunden hinzufügen")
            }
        }
        .padding(18)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    // MARK: - Step-by-step Instructions

    private var instructionsCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Ablauf für \(selectedOption.title)")
                    .font(.headline)
                Spacer()
                Label(selectedTemp.rawValue, systemImage: selectedTemp.iconName)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)
            }

            ForEach(selectedOption.steps(for: selectedTemp)) { step in
                HStack(alignment: .top, spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(selectedOption.accentColor.opacity(0.15))
                            .frame(width: 34, height: 34)
                        Image(systemName: step.icon)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(selectedOption.accentColor)
                    }

                    VStack(alignment: .leading, spacing: 3) {
                        Text("\(step.id). \(step.title)")
                            .font(.subheadline.weight(.semibold))
                        Text(step.detail)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
        .padding(18)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}

#Preview {
    ContentView(lockManager: AppLockManager())
}
