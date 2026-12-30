import SwiftUI
import AVFoundation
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

/// 1.3: a soft tone at each change of breath, off by default (Settings), like the web app's chime.
/// Higher going in, lower going out, the middle for a hold. The tones are made here, a few KB of
/// 16-bit PCM, so there is no audio file to ship. On iPhone the session is ambient: it mixes with
/// music and stays quiet when the ring switch is on silent.
@MainActor
enum Chime {
    private static var players: [Phase: AVAudioPlayer] = [:]
    private static var ready = false

    static func play(_ phase: Phase) {
        if !ready {
            ready = true
            #if os(iOS)
            try? AVAudioSession.sharedInstance().setCategory(.ambient)
            #endif
        }
        if players[phase] == nil, let p = try? AVAudioPlayer(data: tone(hz: hz(phase))) {
            p.volume = 0.6
            p.prepareToPlay()
            players[phase] = p
        }
        guard let p = players[phase] else { return }
        p.currentTime = 0
        p.play()
    }

    private static func hz(_ phase: Phase) -> Double {
        switch phase {
        case .inhale: 523.25            // C5
        case .exhale: 392.0             // G4
        case .holdIn, .holdOut: 440.0   // A4, the web app's note
        case .rest: 329.63              // E4: the open timer's bell, at its start and every session's end
        }
    }

    /// 0.45 s of sine: a 12 ms rise, an exponential fade, silence at the end, as a WAV in memory.
    static func tone(hz: Double, seconds: Double = 0.45, rate: Int = 22_050) -> Data {
        let n = Int(Double(rate) * seconds)
        var pcm = Data(capacity: n * 2)
        for i in 0..<n {
            let t = Double(i) / Double(rate)
            let env = min(1, t / 0.012) * exp(-t * 9) * min(1, (seconds - t) / 0.02)   // and a last 20 ms to silence, no click
            let v = Int16(max(-1, min(1, sin(2 * .pi * hz * t) * env * 0.3)) * Double(Int16.max))
            withUnsafeBytes(of: v.littleEndian) { pcm.append(contentsOf: $0) }
        }
        var wav = Data()
        func put<T: FixedWidthInteger>(_ x: T) { withUnsafeBytes(of: x.littleEndian) { wav.append(contentsOf: $0) } }
        wav.append(contentsOf: Array("RIFF".utf8)); put(UInt32(36 + pcm.count))
        wav.append(contentsOf: Array("WAVEfmt ".utf8)); put(UInt32(16)); put(UInt16(1)); put(UInt16(1))
        put(UInt32(rate)); put(UInt32(rate * 2)); put(UInt16(2)); put(UInt16(16))
        wav.append(contentsOf: Array("data".utf8)); put(UInt32(pcm.count))
        wav.append(pcm)
        return wav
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
    /// Set when the session is a guided meditation: its lines show in place of the breath words.
    private(set) var meditation: Meditation.Guided?
    private(set) var total: Double = 0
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
    /// Whole breaths taken so far. Open has no breaths to count.
    var breaths: Int {
        guard let pattern, pattern.cycle > 0 else { return 0 }
        return Int((total - left) / pattern.cycle)
    }

    func begin(_ pattern: Pattern, minutes: Int, now: Date = .now, meditation: Meditation.Guided? = nil) {
        self.pattern = pattern
        self.meditation = meditation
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
        let ticking = Timer(timeInterval: 1.0 / 60, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.step(now: .now) }
        }
        RunLoop.main.add(ticking, forMode: .common)   // keeps going while a menu is open or a window is dragged
        timer = ticking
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
        var t = now.timeIntervalSince(start)
        if t < 0 { self.start = now; t = 0 }   // the clock was set back: start over rather than count below zero
        if t >= total { return finish(seconds: Int(total), done: true) }
        let tick = pattern.tick(at: t)
        if tick.phase != lastPhase { lastPhase = tick.phase; onPhase?(tick.phase) }
        self.tick = tick
        left = total - t
    }

    func stop(now: Date = .now) {
        guard let start else { return }
        finish(seconds: Int(min(total, max(0, (pausedAt ?? now).timeIntervalSince(start)))), done: false)
    }

    private func finish(seconds: Int, done: Bool) {
        let name = meditation?.name ?? pattern?.name ?? ""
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
