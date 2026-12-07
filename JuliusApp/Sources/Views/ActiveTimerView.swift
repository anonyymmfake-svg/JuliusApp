import SwiftUI

struct ActiveTimerView: View {
    @ObservedObject var timerManager: EggTimerManager
    @Binding var selectedOption: EggDoneness
    let selectedSize: EggSize
    let selectedTemp: EggStartTemp
    let onDismiss: () -> Void

    @State private var showInstructions = false
    @State private var dragOffset: CGFloat = 0

    private let bgColor = Color(red: 0.168, green: 0.168, blue: 0.172) // #2B2B2C
    private let accentYellow = Color(red: 1.0, green: 0.835, blue: 0.118) // #FFD51E

    private var formattedSpacedTime: String {
        let clamped = max(0, timerManager.remainingSeconds)
        let mins = clamped / 60
        let secs = clamped % 60
        return String(format: "%02d : %02d", mins, secs)
    }

    var body: some View {
        ZStack {
            bgColor.ignoresSafeArea()

            VStack(spacing: 0) {
                topBar
                    .padding(.horizontal, 20)
                    .padding(.top, 12)

                donenessPillBar
                    .padding(.horizontal, 16)
                    .padding(.top, 18)

                Spacer()

                // Center Egg Hero + subtle progress ring
                ZStack {
                    Circle()
                        .stroke(Color.white.opacity(0.06), lineWidth: 5)
                        .frame(width: 248, height: 248)

                    Circle()
                        .trim(from: 0, to: timerManager.progress)
                        .stroke(
                            timerManager.isFinished ? Color.green : accentYellow,
                            style: StrokeStyle(lineWidth: 5, lineCap: .round)
                        )
                        .frame(width: 248, height: 248)
                        .rotationEffect(.degrees(-90))
                        .animation(.easeInOut(duration: 0.25), value: timerManager.progress)

                    StylizedEggView(
                        optionId: selectedOption.id,
                        isRunning: timerManager.isRunning,
                        isFinished: timerManager.isFinished
                    )
                    .frame(width: 170, height: 212)
                }

                // Giant Spaced Countdown ("04 : 00")
                Text(formattedSpacedTime)
                    .font(.system(size: 62, weight: .bold, design: .rounded).monospacedDigit())
                    .foregroundStyle(timerManager.isFinished ? Color.green : .white)
                    .padding(.top, 32)

                if timerManager.isFinished {
                    Text("FERTIG! JETZT ABSCHRECKEN")
                        .font(.caption.weight(.bold))
                        .tracking(1.4)
                        .foregroundStyle(.green)
                        .padding(.top, 6)
                } else {
                    Text("\(selectedOption.title.uppercased()) · \(selectedSize.label.uppercased())")
                        .font(.caption.weight(.semibold))
                        .tracking(1.2)
                        .foregroundStyle(.white.opacity(0.5))
                        .padding(.top, 6)
                }

                Spacer()

                // Bright Yellow Primary Pill Button (matches screenshot)
                VStack(spacing: 14) {
                    Button {
                        if timerManager.isRunning {
                            timerManager.pause()
                        } else if timerManager.isFinished {
                            timerManager.reset()
                            timerManager.start(eggTitle: selectedOption.title)
                        } else {
                            timerManager.start(eggTitle: selectedOption.title)
                        }
                    } label: {
                        Text(primaryButtonTitle)
                            .font(.headline.weight(.bold))
                            .tracking(1.0)
                            .frame(maxWidth: 240)
                            .padding(.vertical, 16)
                            .background(timerManager.isFinished ? Color.green : accentYellow)
                            .foregroundStyle(bgColor)
                            .clipShape(Capsule())
                    }

                    HStack(spacing: 24) {
                        Button {
                            timerManager.addThirtySeconds(eggTitle: selectedOption.title)
                        } label: {
                            Text("+30 Sek.")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.white.opacity(0.75))
                        }

                        Button {
                            timerManager.reset()
                            onDismiss()
                        } label: {
                            Text("Abbrechen")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.white.opacity(0.55))
                        }
                    }
                }

                // Bottom swipe/tap hint (matches screenshot)
                Button {
                    onDismiss()
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: "chevron.down")
                            .font(.caption.weight(.bold))
                        Text("Zum Anpassen nach unten wischen")
                            .font(.caption.weight(.medium))
                    }
                    .foregroundStyle(.white.opacity(0.55))
                    .padding(.top, 22)
                    .padding(.bottom, 16)
                }
            }
            .offset(y: max(0, dragOffset))
        }
        .preferredColorScheme(.dark)
        .gesture(
            DragGesture()
                .onChanged { value in
                    if value.translation.height > 0 {
                        dragOffset = value.translation.height
                    }
                }
                .onEnded { value in
                    if value.translation.height > 110 {
                        onDismiss()
                    } else {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                            dragOffset = 0
                        }
                    }
                }
        )
        .sheet(isPresented: $showInstructions) {
            NavigationStack {
                List {
                    Section("Ablauf: \(selectedOption.title)") {
                        ForEach(selectedOption.steps(for: selectedTemp)) { step in
                            VStack(alignment: .leading, spacing: 4) {
                                Label("\(step.id). \(step.title)", systemImage: step.icon)
                                    .font(.subheadline.weight(.semibold))
                                Text(step.detail)
                                    .font(.footnote)
                                    .foregroundStyle(.secondary)
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
                .navigationTitle("Anleitung")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Fertig") { showInstructions = false }
                    }
                }
            }
        }
    }

    private var primaryButtonTitle: String {
        if timerManager.isRunning { return "PAUSE" }
        if timerManager.isFinished { return "NEU STARTEN" }
        return "START"
    }

    // MARK: - Top Bar

    private var topBar: some View {
        HStack {
            Button {
                onDismiss()
            } label: {
                Image(systemName: "line.3.horizontal")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(accentYellow)
                    .frame(width: 36, height: 36)
            }
            .accessibilityLabel("Zurück zur Übersicht")

            Spacer()

            Button {
                showInstructions = true
            } label: {
                Image(systemName: "info.circle")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(accentYellow)
                    .frame(width: 36, height: 36)
            }
            .accessibilityLabel("Anleitung anzeigen")
        }
    }

    // MARK: - Top Pill Tabs

    private var donenessPillBar: some View {
        HStack(spacing: 6) {
            ForEach(EggDoneness.allOptions) { option in
                let isSelected = option.id == selectedOption.id
                Button {
                    guard !timerManager.isRunning else { return }
                    withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                        selectedOption = option
                    }
                } label: {
                    Text(shortLabel(for: option))
                        .font(.caption.weight(.bold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .padding(.vertical, 9)
                        .frame(maxWidth: .infinity)
                        .background(isSelected ? accentYellow : Color.clear)
                        .foregroundStyle(isSelected ? bgColor : .white.opacity(timerManager.isRunning ? 0.35 : 0.78))
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func shortLabel(for option: EggDoneness) -> String {
        switch option.id {
        case "soft": return "WEICH"
        case "waxy": return "WACHS"
        case "medium": return "FEST"
        case "hard": return "HART"
        default: return option.title.uppercased()
        }
    }
}

// MARK: - Stylized Vector Egg Graphic (matches dark-mode reference)

private struct EggSilhouette: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: w * 0.50, y: h * 0.02))
        path.addCurve(
            to: CGPoint(x: w * 0.96, y: h * 0.60),
            control1: CGPoint(x: w * 0.80, y: h * 0.02),
            control2: CGPoint(x: w * 0.98, y: h * 0.34)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.50, y: h * 0.98),
            control1: CGPoint(x: w * 0.94, y: h * 0.86),
            control2: CGPoint(x: w * 0.76, y: h * 0.98)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.04, y: h * 0.60),
            control1: CGPoint(x: w * 0.24, y: h * 0.98),
            control2: CGPoint(x: w * 0.06, y: h * 0.86)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.50, y: h * 0.02),
            control1: CGPoint(x: w * 0.02, y: h * 0.34),
            control2: CGPoint(x: w * 0.20, y: h * 0.02)
        )
        path.closeSubpath()
        return path
    }
}

private struct StylizedEggView: View {
    let optionId: String
    let isRunning: Bool
    let isFinished: Bool

    @State private var pulse = false

    private var yolkOuterColor: Color {
        switch optionId {
        case "soft": return Color(red: 1.0, green: 0.60, blue: 0.02)
        case "waxy": return Color(red: 1.0, green: 0.70, blue: 0.05)
        case "medium": return Color(red: 1.0, green: 0.79, blue: 0.14)
        default: return Color(red: 0.97, green: 0.87, blue: 0.32)
        }
    }

    private var yolkInnerColor: Color {
        switch optionId {
        case "soft": return Color(red: 1.0, green: 0.82, blue: 0.18)
        case "waxy": return Color(red: 1.0, green: 0.84, blue: 0.25)
        case "medium": return Color(red: 1.0, green: 0.88, blue: 0.38)
        default: return Color(red: 0.99, green: 0.92, blue: 0.52)
        }
    }

    private var coreColor: Color {
        switch optionId {
        case "soft": return Color(red: 0.98, green: 0.52, blue: 0.02)
        case "waxy": return Color(red: 0.98, green: 0.64, blue: 0.06)
        case "medium": return Color(red: 0.96, green: 0.74, blue: 0.12)
        default: return Color.clear
        }
    }

    var body: some View {
        ZStack {
            // Soft shadow behind egg
            EggSilhouette()
                .fill(Color.black.opacity(0.35))
                .offset(x: 6, y: 10)
                .blur(radius: 6)

            // Crisp white egg body
            EggSilhouette()
                .fill(
                    LinearGradient(
                        colors: [Color.white, Color(white: 0.93)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    EggSilhouette()
                        .stroke(Color.black.opacity(0.65), lineWidth: 2.5)
                )

            // Yolk positioned naturally in lower half of the egg
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [yolkInnerColor, yolkOuterColor],
                            center: .topLeading,
                            startRadius: 8,
                            endRadius: 56
                        )
                    )
                    .frame(width: 96, height: 96)
                    .overlay(
                        Circle()
                            .stroke(yolkOuterColor.opacity(0.85), lineWidth: 3)
                    )

                if optionId != "hard" {
                    Ellipse()
                        .fill(coreColor.opacity(optionId == "soft" ? 0.65 : 0.45))
                        .frame(width: optionId == "soft" ? 50 : 42, height: optionId == "soft" ? 58 : 48)
                        .offset(x: 4, y: 4)
                }

                // Subtle glossy highlight (stronger for soft & waxy)
                if optionId == "soft" || optionId == "waxy" {
                    Circle()
                        .fill(Color.white.opacity(0.55))
                        .frame(width: 14, height: 14)
                        .offset(x: -18, y: -18)
                }
            }
            .offset(y: 26)
        }
        .scaleEffect(isRunning && pulse ? 1.03 : 1.0)
        .onAppear {
            if isRunning {
                withAnimation(.easeInOut(duration: 1.4).repeatForever(autoreverses: true)) {
                    pulse = true
                }
            }
        }
        .onChange(of: isRunning) { running in
            if running {
                withAnimation(.easeInOut(duration: 1.4).repeatForever(autoreverses: true)) {
                    pulse = true
                }
            } else {
                withAnimation(.easeOut(duration: 0.25)) {
                    pulse = false
                }
            }
        }
    }
}
