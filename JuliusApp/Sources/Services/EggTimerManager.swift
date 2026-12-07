import AudioToolbox
import Combine
import Foundation
import UIKit
import UserNotifications

@MainActor
final class EggTimerManager: ObservableObject {
    @Published private(set) var totalSeconds: Int
    @Published private(set) var remainingSeconds: Int
    @Published private(set) var isRunning = false
    @Published private(set) var isFinished = false

    private var endDate: Date?
    private var cancellable: AnyCancellable?
    private let notificationId = "de.julius.app.eggtimer.done"

    init(initialSeconds: Int) {
        self.totalSeconds = initialSeconds
        self.remainingSeconds = initialSeconds
    }

    var progress: Double {
        guard totalSeconds > 0 else { return 0 }
        return min(1.0, max(0.0, Double(totalSeconds - remainingSeconds) / Double(totalSeconds)))
    }

    var formattedRemaining: String {
        Self.format(seconds: remainingSeconds)
    }

    static func format(seconds: Int) -> String {
        let clamped = max(0, seconds)
        let mins = clamped / 60
        let secs = clamped % 60
        return String(format: "%02d:%02d", mins, secs)
    }

    func configure(seconds: Int) {
        stopInternal()
        totalSeconds = seconds
        remainingSeconds = seconds
        isFinished = false
    }

    func start(eggTitle: String) {
        guard remainingSeconds > 0 else { return }
        requestNotificationPermissionIfNeeded()

        isFinished = false
        isRunning = true
        let target = Date().addingTimeInterval(TimeInterval(remainingSeconds))
        endDate = target

        scheduleNotification(at: target, eggTitle: eggTitle)
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()

        cancellable?.cancel()
        cancellable = Timer.publish(every: 0.25, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.tick()
            }
    }

    func pause() {
        guard isRunning else { return }
        tick()
        isRunning = false
        endDate = nil
        cancellable?.cancel()
        cancellable = nil
        cancelNotification()
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    func reset() {
        stopInternal()
        remainingSeconds = totalSeconds
        isFinished = false
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    func addThirtySeconds(eggTitle: String) {
        totalSeconds += 30
        remainingSeconds += 30
        isFinished = false
        if isRunning {
            let target = Date().addingTimeInterval(TimeInterval(remainingSeconds))
            endDate = target
            scheduleNotification(at: target, eggTitle: eggTitle)
        }
    }

    func syncAfterForeground() {
        guard isRunning else { return }
        tick()
    }

    private func tick() {
        guard let endDate else { return }
        let left = Int(ceil(endDate.timeIntervalSinceNow))
        if left <= 0 {
            remainingSeconds = 0
            stopInternal()
            isFinished = true
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            AudioServicesPlaySystemSound(1005)
        } else if left != remainingSeconds {
            remainingSeconds = left
        }
    }

    private func stopInternal() {
        isRunning = false
        endDate = nil
        cancellable?.cancel()
        cancellable = nil
        cancelNotification()
    }

    private func requestNotificationPermissionIfNeeded() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
    }

    private func scheduleNotification(at date: Date, eggTitle: String) {
        cancelNotification()
        let content = UNMutableNotificationContent()
        content.title = "Eier sind fertig!"
        content.body = "Deine Eier (\(eggTitle)) können jetzt abgeschreckt werden."
        content.sound = .default

        let interval = max(1, date.timeIntervalSinceNow)
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: interval, repeats: false)
        let request = UNNotificationRequest(identifier: notificationId, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }

    private func cancelNotification() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [notificationId])
    }
}
