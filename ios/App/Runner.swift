import SwiftUI
#if os(iOS)
import UIKit
#else
import AppKit
#endif

enum Haptics {
    static func pulse(_ phase: Phase) {
        #if os(iOS)
        UIImpactFeedbackGenerator(style: phase == .inhale ? .soft : .light).impactOccurred()
        #else
        NSHapticFeedbackManager.defaultPerformer.perform(.alignment, performanceTime: .now)
        #endif
    }

    static func done() {
        #if os(iOS)
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        #else
        NSHapticFeedbackManager.defaultPerformer.perform(.levelChange, performanceTime: .now)
        #endif
    }
}

/// Keeps the screen on while you breathe.
@MainActor
enum Awake {
    #if os(macOS)
    private static var activity: NSObjectProtocol?
    #endif

    static func set(_ on: Bool) {
        #if os(iOS)
        UIApplication.shared.isIdleTimerDisabled = on
        #else
        if let activity { ProcessInfo.processInfo.endActivity(activity) }
        activity = on ? ProcessInfo.processInfo.beginActivity(options: [.userInitiated, .idleDisplaySleepDisabled], reason: "Breathing session") : nil
        #endif
    }
}

/// Drives one session: a timer feeds `tick`, phase changes fire `onPhase`, the end fires `onEnd`.
@MainActor
final class Runner: ObservableObject {
    @Published private(set) var tick: Tick?
    @Published private(set) var left: Double = 0
    /// Seconds breathed in the session that just ended, until `dismiss()`.
    @Published private(set) var finished: Int?
    @Published private var pausedAt: Date?
    private(set) var pattern: Pattern?
    private var total: Double = 0
    private var start: Date?
    private var timer: Timer?
    private var lastPhase: Phase?

    var onPhase: ((Phase) -> Void)?
    /// Pattern name, seconds breathed, whether the timer ran out.
    var onEnd: ((String, Int, Bool) -> Void)?

    var running: Bool { start != nil }
    var paused: Bool { pausedAt != nil }
    /// Running, paused or showing its ending.
    var active: Bool { running || finished != nil }

    func begin(_ pattern: Pattern, minutes: Int, now: Date = .now) {
        self.pattern = pattern
        total = Double(minutes * 60)
        start = now
        lastPhase = nil
        finished = nil
        pausedAt = nil
        step(now: now)
        run()
    }

    private func run() {
        Awake.set(true)
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0 / 60, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.step(now: .now) }
        }
    }

    func pause(now: Date = .now) {
        guard running, !paused else { return }
        pausedAt = now
        timer?.invalidate()
        Awake.set(false)
    }

    func resume(now: Date = .now) {
        guard let start, let pausedAt else { return }
        self.start = start.addingTimeInterval(now.timeIntervalSince(pausedAt))
        self.pausedAt = nil
        run()
    }

    func dismiss() { finished = nil }

    func step(now: Date) {
        guard !paused, let start, let pattern else { return }
        let t = now.timeIntervalSince(start)
        if t >= total { return finish(seconds: Int(total), done: true) }
        let tick = pattern.tick(at: t)
        if tick.phase != lastPhase { lastPhase = tick.phase; onPhase?(tick.phase) }
        self.tick = tick
        left = total - t
    }

    func stop(now: Date = .now) {
        guard let start else { return }
        finish(seconds: Int((pausedAt ?? now).timeIntervalSince(start)), done: false)
    }

    private func finish(seconds: Int, done: Bool) {
        let name = pattern?.name ?? ""
        timer?.invalidate()
        timer = nil
        start = nil
        pausedAt = nil
        tick = nil
        Awake.set(false)
        if seconds >= Library.shortest { finished = seconds }
        onEnd?(name, seconds, done)
    }
}
