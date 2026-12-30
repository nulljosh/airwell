import SwiftUI
import WatchKit

/// The phone app's patterns on the wrist: pick one, pick a length, and follow the taps.
struct ContentView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage("selected") private var selected = Pattern.presets[0].id.uuidString
    @AppStorage("minutes") private var minutes = 3
    @StateObject private var session = WatchSession()

    private var pattern: Pattern { Pattern.presets.first { $0.id.uuidString == selected } ?? Pattern.presets[0] }

    var body: some View {
        Group {
            if let start = session.start { running(start) } else { setup }
        }
        #if DEBUG
        .onAppear { if UserDefaults.standard.bool(forKey: "demo") { session.begin(pattern, minutes: minutes) } }   // screenshots
        #endif
    }

    private var setup: some View {
        NavigationStack {
            Form {
                Picker("Pattern", selection: $selected) {
                    ForEach(Pattern.presets) { Text($0.title).tag($0.id.uuidString) }
                }
                Picker("Length", selection: $minutes) {
                    ForEach([1, 3, 5, 10], id: \.self) { Text("\($0) min").tag($0) }
                }
                Button("Begin") { session.begin(pattern, minutes: minutes) }
                    .frame(maxWidth: .infinity)
                    .foregroundStyle(Palette.night.breath.color)
            }
            .navigationTitle("Airwell")
        }
    }

    private func running(_ start: Date) -> some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30)) { context in
            let passed = max(0, context.date.timeIntervalSince(start))
            let tick = session.pattern.tick(at: passed)
            let left = max(0, session.total - passed)
            VStack(spacing: 6) {
                // Reduce Motion: the circle holds still and brightens and dims instead.
                Circle().fill(Palette.night.breath.color.opacity(reduceMotion ? tick.scale : 1))
                    .scaleEffect(reduceMotion ? 0.75 : tick.scale)
                    .overlay {
                        if !session.pattern.isOpen {
                            Text(Int(tick.remaining.rounded(.up)), format: .number)
                                .font(.title3.weight(.semibold)).monospacedDigit()
                                .foregroundStyle(Palette.night.onBreath.color)
                        }
                    }
                    .accessibilityHidden(true)
                Text(tick.phase.label).font(.headline)
                HStack {
                    Text(Duration.seconds(left.rounded(.up)).formatted(.time(pattern: .minuteSecond)))
                        .monospacedDigit().foregroundStyle(.secondary)
                    Spacer()
                    Button("End", systemImage: "xmark") { session.end() }
                        .labelStyle(.iconOnly).buttonStyle(.bordered).buttonBorderShape(.circle).controlSize(.small)
                }
                .font(.footnote)
            }
            .padding(.horizontal, 8)
        }
    }
}

/// Times the taps. A mindfulness session keeps the app going with the wrist down, so they carry on in the dark.
@MainActor
final class WatchSession: ObservableObject {
    @Published private(set) var start: Date?
    private(set) var pattern = Pattern.presets[0]
    private(set) var total: Double = 0
    private var runtime: WKExtendedRuntimeSession?
    private var taps: Task<Void, Never>?

    func begin(_ pattern: Pattern, minutes: Int) {
        self.pattern = pattern
        total = Double(minutes * 60)
        let now = Date.now
        start = now
        runtime = WKExtendedRuntimeSession()
        runtime?.start()
        taps = Task { [weak self, total] in
            while !Task.isCancelled {
                let passed = Date.now.timeIntervalSince(now)
                guard passed < total else { break }
                // A hair past the edge, so rounding never lands on the phase that just ended.
                let tick = pattern.tick(at: passed + 0.01)
                Self.tap(tick.phase)
                let next = pattern.isOpen ? total : min(total, passed + 0.01 + tick.remaining)
                try? await Task.sleep(for: .seconds(max(0.02, next - Date.now.timeIntervalSince(now))))
            }
            guard !Task.isCancelled else { return }
            WKInterfaceDevice.current().play(.success)
            self?.end()
        }
    }

    func end() {
        taps?.cancel()
        runtime?.invalidate()
        runtime = nil
        start = nil
    }

    private static func tap(_ phase: Phase) {
        WKInterfaceDevice.current().play(phase == .inhale ? .directionUp : phase == .exhale ? .directionDown : .click)
    }
}
